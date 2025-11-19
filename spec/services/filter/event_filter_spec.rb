
require 'rails_helper'

RSpec.describe Filter::EventFilter, type: :service do
  let!(:event1) { create(:event, date: 5.days.ago) }
  let!(:event2) { create(:event, date: Date.current) }
  let!(:event3) { create(:event, date: 5.days.from_now) }

  describe '#call' do
    context 'when filtering by date range' do
      it 'returns events within the specified date range' do
        filters = { date_from: 6.days.ago, date_to: 4.days.from_now }
        filtered_events = described_class.new.call(filters)
        expect(filtered_events).to include(event1, event2)
        expect(filtered_events).not_to include(event3)
      end

      it 'returns events from date_from to today if date_to is not present' do
        filters = { date_from: 6.days.ago }
        filtered_events = described_class.new.call(filters)
        expect(filtered_events).to include(event1, event2)
        expect(filtered_events).not_to include(event3)
      end

      it 'returns events from default past to date_to if date_from is not present' do
        filters = { date_to: 6.days.from_now }
        filtered_events = described_class.new.call(filters)
        expect(filtered_events).to include(event1, event2, event3)
      end

      it 'returns all events if no date filters are present' do
        filters = {}
        filtered_events = described_class.new.call(filters)
        expect(filtered_events).to include(event1, event2, event3)
      end

      it 'returns an empty collection if date_from is after date_to' do
        filters = { date_from: 5.days.from_now, date_to: 5.days.ago }
        filtered_events = described_class.new.call(filters)
        expect(filtered_events).to be_empty
      end

      it 'returns events for a single day if date_from and date_to are the same' do
        filters = { date_from: Date.current, date_to: Date.current }
        filtered_events = described_class.new.call(filters)
        expect(filtered_events).to include(event2)
        expect(filtered_events).not_to include(event1, event3)
      end
    end
  end
end
