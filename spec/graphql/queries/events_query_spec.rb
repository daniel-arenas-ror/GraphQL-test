require 'rails_helper'

RSpec.describe 'Events Query', type: :request do
  describe 'events query' do
    # TODO: This test will fail until candidates implement the query
    # This is intentional - it shows candidates what they need to implement

    it 'returns a list of events' do
      # Create test data
      create_list(:event, 5)

      query = <<~GQL
        query {
          events {
            id
            name
            city
            category
          }
        }
      GQL

      post '/graphql', params: { query: query }

      json = JSON.parse(response.body)
      data = json['data']['events']

      expect(data.length).to eq(5)
    end

    it 'filters events by category' do
      create(:event, category: 'concert')
      create(:event, category: 'sports')

      query = <<~GQL
        query {
          events(filters: { category: "concert" }) {
            id
            category
          }
        }
      GQL

      post '/graphql', params: { query: query }

      json = JSON.parse(response.body)
      data = json['data']['events']

      expect(data.length).to eq(1)
      expect(data.first['category']).to eq('concert')
    end

    it 'filters events by city' do
      city_filter = 'New York'
      create(:event, city: city_filter)
      create(:event, city: 'London')
      create(:event, city: 'Paris')

      query = <<~GQL
        query {
          events(filters: { city: "#{city_filter}" }) {
            id
            city
          }
        }
      GQL

      post '/graphql', params: { query: query }

      json = JSON.parse(response.body)
      data = json['data']['events']

      expect(data.length).to eq(1)
      expect(data.first['city']).to eq(city_filter)
    end

    context 'filter by date range' do
      before do
        create(:event, date: Date.current - 5.days)
        create(:event, date: Date.current)
        create(:event, date: Date.current + 5.days)
      end


      it 'return 2 events' do
        query = <<~GQL
          query {
            events(filters: { dateFrom: "#{(Date.current - 6.days).iso8601}" }) {
              id
              date
            }
          }
        GQL

        post '/graphql', params: { query: query }
        json = JSON.parse(response.body)
        data = json['data']['events']

        expect(data.length).to eq(2)
      end

      it 'return 3 events large date range' do
        query = <<~GQL
          query {
            events(filters: { dateFrom: "#{(Date.current - 6.days).iso8601}", dateTo: "#{(Date.current + 6.days).iso8601}" }) {
              id
              date
            }
          }
        GQL

        post '/graphql', params: { query: query }
        json = JSON.parse(response.body)
        data = json['data']['events']

        expect(data.length).to eq(3)
      end

      it 'return 3 events without date range' do
        query = <<~GQL
          query {
            events(filters:{}) {
              id
              date
            }
          }
        GQL

        post '/graphql', params: { query: query }
        json = JSON.parse(response.body)
        data = json['data']['events']

        expect(data.length).to eq(3)
      end
    end

    context 'with a large dataset' do
      it 'performs well' do
        create_list(:event, 1100, category: 'concert')
        query = <<~GQL
          query {
            events(filters: { category: "concert" }, limit: 100, offset: 1000) {
              id
            }
          }
        GQL

        start_time = Time.now
        post '/graphql', params: { query: query }
        end_time = Time.now

        expect(response).to have_http_status(:ok)

        p "end_time - start_time"
        p end_time - start_time
        expect(end_time - start_time).to be < 0.1
      end
    end

    # TODO: Candidates should add more tests:
    # - Test pagination
  end
end
