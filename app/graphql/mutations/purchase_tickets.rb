module Mutations
  class PurchaseTickets < BaseMutation
    description "Purchase tickets for an event"

    # Input fields
    argument :event_id, ID, required: true
    argument :customer_email, String, required: true
    argument :customer_name, String, required: true
    argument :quantity, Integer, required: true

    # Return fields
    field :purchase, Types::PurchaseType, null: true
    field :errors, [String], null: false

    # ============================================================
    # FEATURE 2: Ticket Purchase with Availability
    # ============================================================
    # TODO: Implement this mutation to handle ticket purchases
    # Requirements:
    # - Check if enough tickets are available before purchase
    # - Update the event's available_tickets atomically
    # - Handle the race condition when multiple users buy simultaneously
    # - Return appropriate errors if purchase fails
    #
    # Critical Questions to Consider:
    # - What happens if 2 users try to buy the last ticket at the same time?
    # - Should you use MongoDB transactions?
    # - Can you use atomic operators like $inc?
    # - How do you ensure data consistency?
    def resolve(event_id:, customer_email:, customer_name:, quantity:)
      event = Event.find_by(id: event_id)

      return handle_error("Quantity must be greater than 0") if quantity <= 0
      today_key = Date.today.strftime("%Y-%m-%d")

      update_result = Event.collection.find(
        { 
          _id: event.id, # Ensure we target the correct event
          # This filter performs the concurrent check: only proceed if enough tickets exist.
          available_tickets: { '$gte' => quantity }
        }
      ).update_one(
        # UPDATE OPERATION:
        { 
          # Atomically decrement the available_tickets field
          '$inc' => {
            available_tickets: -quantity,
            tickets_sold_count: quantity,
            "daily_sales_counts.#{today_key}" => quantity,
          }
        }
      )

      if update_result.matched_count == 1
        event.reload

        purchase = Purchase.create!(
          event: event,
          customer_email: customer_email,
          customer_name: customer_name,
          quantity: quantity,
          total_price: quantity * event.price,
          total_price: event.price * quantity # Use the price from the event model
        )
        
        { purchase: purchase, errors: [] }
      else
        handle_error("Not enough available tickets for this purchase.")
      end
    rescue Mongoid::Errors::DocumentNotFound => e
      handle_error("Event not found")
    rescue Mongoid::Errors::Validations => e
      # Catch validation errors from the Purchase creation
      handle_error(e.message)
    rescue => e
      # Handle other unexpected errors
      handle_error("An unexpected error occurred: #{e.message}")
    end

    private

    def handle_error(message)
      { purchase: nil, errors: [message] }
    end
  end
end
