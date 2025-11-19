class Event
  include Mongoid::Document
  include Mongoid::Timestamps

  field :name, type: String
  field :description, type: String
  field :date, type: DateTime
  field :venue, type: String
  field :city, type: String
  field :category, type: String
  field :total_tickets, type: Integer
  field :available_tickets, type: Integer
  field :price, type: Float
  field :daily_sales_counts, type: Hash, default: {}
  field :tickets_sold_count, type: Integer, default: 0 

  # Relationships
  has_many :purchases

  # Validations
  validates :name, presence: true
  validates :date, presence: true
  validates :venue, presence: true
  validates :city, presence: true
  validates :category, presence: true
  validates :total_tickets, presence: true, numericality: { greater_than: 0 }
  validates :available_tickets, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :price, presence: true, numericality: { greater_than: 0 }

  index({ city: 1, category: 1 }, { background: true })
  # Add an index on the counter for fast ranking reads
  index({ tickets_sold_count: -1 }) 


  def self.ranked_by_time_series_counter(days: 7, limit: 10)
    start_date = days.days.ago.to_date
    date_keys = (start_date..Date.today).map { |d| d.strftime("%Y-%m-%d") }

    # 1. Fetch all events (or scope them down first)
    all_events = Event.all.to_a

    # 2. Calculate sales for the window in Ruby memory
    ranked_events = all_events.map do |event|
      sales_in_window = date_keys.sum do |date_key|
        event.daily_sales_counts[date_key] || 0
      end
      # Return the event object and the calculated sales count
      { event: event, sales: sales_in_window }
    end

    # 3. Sort and limit the results, returning only the Event objects
    ranked_events
      .sort_by { |item| -item[:sales] } # Sort descending by sales
      .take(limit)
      .map { |item| item[:event] }
  end
end
