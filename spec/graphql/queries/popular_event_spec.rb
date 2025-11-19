require 'rails_helper'

RSpec.describe 'Popular Events', type: :request do
  let(:event_1) { create(:event, available_tickets: 100) }
  let(:event_2) { create(:event, available_tickets: 100) }
  let(:event_3) { create(:event, available_tickets: 100) }

  it 'returns a list of events' do
    record_sales(event_1)

    query = <<~GQL
      query {
        popularEvents(limit: 2) {
          id
        }
      }
    GQL

    post '/graphql', params: { query: query }

    json = JSON.parse(response.body)
    data = json['data']['popularEvents']

    expect(data.first).to eq({ 'id' => event_1.id.to_s })
  end

  it 'return event most popular' do
    record_sales(event_2)
    record_sales(event_2)

    query = <<~GQL
      query {
        popularEvents(limit: 2) {
          id
          ticketsSoldCount
        }
      }
    GQL

    post '/graphql', params: { query: query }

    json = JSON.parse(response.body)
    data = json['data']['popularEvents']

    expect(data.first).to eq({ 'id' => event_2.id.to_s, 'ticketsSoldCount' => 2 })
  end

  it 'returns a list of events with most ticket sell ones' do
    record_sales(event_2)
    record_sales(event_2)
    record_sales(event_3, quantity: 5)

    query = <<~GQL
      query {
        popularEvents(limit: 2) {
          id
          ticketsSoldCount
        }
      }
    GQL

    post '/graphql', params: { query: query }

    json = JSON.parse(response.body)
    data = json['data']['popularEvents']

    expect(data.first).to eq({ 'id' => event_3.id.to_s, 'ticketsSoldCount' => 5 })
  end
end

private

def record_sales(event, quantity: 1)
  mutation = <<~GQL
    mutation {
      purchaseTickets(
        input:{
          eventId: "#{event.id}",
          customerEmail: "#{Faker::Internet.email}",
          customerName: "#{Faker::Name.name}",
          quantity: #{quantity}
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
  event.reload
end
