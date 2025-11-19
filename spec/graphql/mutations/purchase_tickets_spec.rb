require 'rails_helper'

RSpec.describe 'PurchaseTickets Mutation', type: :request do
  describe 'purchaseTickets mutation' do
    let(:event) { create(:event, available_tickets: 100) }

    # TODO: This test will fail until candidates implement the mutation
    # This is intentional - it shows candidates what they need to implement

    it 'successfully purchases tickets' do
      mutation = <<~GQL
        mutation {
          purchaseTickets(
            input:{
              eventId: "#{event.id}",
              customerEmail: "test@example.com",
              customerName: "John Doe",
              quantity: 2
        } 
          ) {
            purchase {
              id
              quantity
              customerEmail
            }
            errors
          }
        }
      GQL

      post '/graphql', params: { query: mutation }

      json = JSON.parse(response.body)
      data = json['data']['purchaseTickets']

      expect(data['errors']).to be_empty
      expect(data['purchase']['quantity']).to eq(2)
      expect(data['purchase']['customerEmail']).to eq('test@example.com')

      # Verify tickets were decremented
      event.reload
      expect(event.available_tickets).to eq(98)
    end

    it 'returns error when not enough tickets available' do
      mutation = <<~GQL
        mutation {
          purchaseTickets(
            input:{
              eventId: "#{event.id}",
              customerEmail: "test@example.com",
              customerName: "John Doe",
              quantity: 101
            }
          ) {
            purchase {
              id
            }
            errors
          }
        }
      GQL

      post '/graphql', params: { query: mutation }

      json = JSON.parse(response.body)
      data = json['data']['purchaseTickets']

      expect(data['errors']).not_to be_empty
      expect(data['purchase']).to be_nil
    end

    it 'returns error with invalid event id' do
      mutation = <<~GQL
        mutation {
          purchaseTickets(
            input:{
              eventId: "INVALID_EVENT_ID",
              customerEmail: "test@example.com",
              customerName: "John Doe",
              quantity: 101
            }
          ) {
            purchase {
              id
            }
            errors
          }
        }
      GQL

      post '/graphql', params: { query: mutation }

      json = JSON.parse(response.body)
      data = json['data']['purchaseTickets']

      expect(data['errors']).not_to be_empty
      expect(data['errors'].first).to eq("Event not found")
      expect(data['purchase']).to be_nil
    end

    context 'concurrency' do
      it 'handles concurrent purchases correctly' do
        event = create(:event, available_tickets: 1)
        
        barrier = Concurrent::CyclicBarrier.new(2)
        
        results = []
        
        t1 = Thread.new do
          barrier.wait
          post '/graphql', params: {
            query: purchase_tickets_mutation(event.id, 1, 'user1@example.com')
          }
          results << JSON.parse(response.body)
        end
        
        t2 = Thread.new do
          barrier.wait
          post '/graphql', params: {
            query: purchase_tickets_mutation(event.id, 1, 'user2@example.com')
          }
          results << JSON.parse(response.body)
        end
        
        [t1, t2].each(&:join)
        
        successful_purchases = results.select { |res| res.dig('data', 'purchaseTickets', 'purchase', 'id') }
        failed_purchases = results.select { |res| res.dig('data', 'purchaseTickets', 'errors')&.any? }
        
        expect(successful_purchases.size).to eq(1)
        expect(failed_purchases.size).to eq(1)
        expect(event.reload.available_tickets).to eq(0)
      end

      it 'handles concurrent purchases correctly with differents quantities' do
        event = create(:event, available_tickets: 2)
        
        barrier = Concurrent::CyclicBarrier.new(3)
        
        results = []
        
        t1 = Thread.new do
          barrier.wait
          post '/graphql', params: {
            query: purchase_tickets_mutation(event.id, 1, 'user1@example.com')
          }
          results << JSON.parse(response.body)
        end
        
        t2 = Thread.new do
          barrier.wait
          post '/graphql', params: {
            query: purchase_tickets_mutation(event.id, 2, 'user2@example.com')
          }
          results << JSON.parse(response.body)
        end

        t3 = Thread.new do
          barrier.wait
          post '/graphql', params: {
            query: purchase_tickets_mutation(event.id, 1, 'user3@example.com')
          }
          results << JSON.parse(response.body)
        end

        [t1, t2, t3].each(&:join)

        successful_purchases = results.select { |res| res.dig('data', 'purchaseTickets', 'purchase', 'id') }
        failed_purchases = results.select { |res| res.dig('data', 'purchaseTickets', 'errors')&.any? }

        expect(successful_purchases.size).to eq(2)
        expect(failed_purchases.size).to eq(1)
        expect(event.reload.available_tickets).to eq(0)
      end
    end

    private

    def purchase_tickets_mutation(event_id, quantity, email)
      <<~GQL
        mutation {
          purchaseTickets(
            input:{
              eventId: "#{event_id}",
              customerEmail: "#{email}",
              customerName: "Test User",
              quantity: #{quantity}
            }
          ) {
            purchase {
              id
            }
            errors
          }
        }
      GQL
    end
  end
end
