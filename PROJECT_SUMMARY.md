# Project Summary - Backend Assessment

## Purpose
This is a 1-hour technical assessment for backend developer candidates focusing on:
- GraphQL API development
- MongoDB/Mongoid usage
- Concurrency and race condition handling
- Scalability considerations
- Testing practices

## Project Structure

```
backend-test/
├── app/
│   ├── models/
│   │   ├── event.rb              # Event model (with TODOs for indexing)
│   │   └── purchase.rb           # Purchase model
│   ├── graphql/
│   │   ├── mutations/
│   │   │   └── purchase_tickets.rb  # TODO: Feature 2 implementation
│   │   └── types/
│   │       ├── query_type.rb        # TODO: Features 1 & 3 implementation
│   │       ├── event_type.rb
│   │       ├── purchase_type.rb
│   │       └── event_filter_input.rb
│   └── controllers/
│       └── graphql_controller.rb
├── spec/
│   ├── models/
│   │   └── event_spec.rb         # Example model tests
│   ├── graphql/
│   │   ├── queries/
│   │   │   └── events_query_spec.rb      # Tests to uncomment
│   │   └── mutations/
│   │       └── purchase_tickets_spec.rb  # Tests to uncomment
│   └── factories/
│       ├── events.rb
│       └── purchases.rb
├── db/
│   └── seeds.rb                  # Creates 1500 events + purchases
├── config/
│   └── mongoid.yml              # MongoDB configuration
├── bin/
│   └── verify_setup             # Setup verification script
├── docker-compose.yml           # Docker setup with MongoDB Atlas Local
├── Dockerfile.dev               # Development Dockerfile
├── README.md                    # Candidate instructions
├── EVALUATOR_GUIDE.md          # Corrector rubric and guide
├── QUICKSTART.md               # Fast reference for candidates
└── PROJECT_SUMMARY.md          # This file
```

## Key Features to Implement

### Feature 1: Event Listings (Query)
**File:** `app/graphql/types/query_type.rb`
**Method:** `events(filters:, limit:, offset:)`
**Focus:** Filtering, pagination, MongoDB indexing

### Feature 2: Ticket Purchase (Mutation) ⚠️ CRITICAL
**File:** `app/graphql/mutations/purchase_tickets.rb`
**Method:** `resolve(...)`
**Focus:** Race condition handling, atomic operations, data consistency

### Feature 3: Popular Events (Query)
**File:** `app/graphql/types/query_type.rb`
**Method:** `popular_events(limit:, days:)`
**Focus:** Aggregation pipelines, performance optimization, caching

## Database Schema

### Event Collection
```ruby
{
  name: String,
  description: String,
  date: DateTime,
  venue: String,
  city: String,
  category: String,        # concert, sports, theater, etc.
  total_tickets: Integer,
  available_tickets: Integer,
  price: Float,
  created_at: DateTime,
  updated_at: DateTime
}
```

### Purchase Collection
```ruby
{
  event_id: ObjectId,
  customer_email: String,
  customer_name: String,
  quantity: Integer,
  total_price: Float,
  created_at: DateTime,
  updated_at: DateTime
}
```

## Technology Stack

- **Framework:** Ruby on Rails 8.0 (API-only)
- **Ruby Version:** 3.2.9
- **Database:** MongoDB 6.0+ (via Mongoid 9.0)
- **GraphQL:** graphql-ruby 2.5+
- **Testing:** RSpec 7.1
- **Containerization:** Docker + Docker Compose
- **Database Image:** MongoDB Atlas Local

## Setup Commands

### Using Docker
```bash
docker-compose up -d
docker-compose exec rails bundle exec rake db:seed
docker-compose exec rails ./bin/verify_setup
```

### Local Development
```bash
bundle install
brew services start mongodb-community  # or Docker
bundle exec rake db:seed
./bin/verify_setup
bundle exec rails server
```

### Running Tests
```bash
bundle exec rspec
bundle exec rspec spec/graphql/queries/events_query_spec.rb
bundle exec rspec --format documentation
```

## Important Files for Candidates

### Must Read
1. `README.md` - Full requirements and instructions
2. `QUICKSTART.md` - Fast reference guide

### Must Edit
1. `app/graphql/types/query_type.rb` - Features 1 & 3
2. `app/graphql/mutations/purchase_tickets.rb` - Feature 2
3. `app/models/event.rb` - Add indexes
4. `spec/**/*_spec.rb` - Uncomment and add tests

### Should Not Modify
- `app/graphql/types/*_type.rb` (type definitions)
- `config/mongoid.yml`
- `docker-compose.yml`
- Database seeds

## Evaluation Criteria

### Feature 1 (25 points)
- Functionality: Filters, pagination work correctly
- Performance: Proper MongoDB indexes
- Code Quality: Clean code, tests pass

### Feature 2 (40 points) ⚠️ MOST IMPORTANT
- Functionality: Purchase creation, ticket updates
- **Race Conditions: Prevents overbooking under concurrent load** (15 pts)
- Code Quality: Error handling, tests

### Feature 3 (20 points)
- Functionality: Correct popularity ranking
- Performance: Efficient queries (aggregation vs N+1)
- Code Quality: Consideration of caching

### General (15 points)
- Code quality and style
- Testing coverage
- Process and communication (from recording)

## Common Solutions

### Feature 2: Atomic Purchase (Best Approach)
```ruby
# Use find_and_modify with condition
event = Event.collection.find_one_and_update(
  { _id: id, available_tickets: { '$gte': quantity } },
  { '$inc': { available_tickets: -quantity } },
  return_document: :after
)
```

### Feature 3: Aggregation Pipeline (Best Approach)
```ruby
Event.collection.aggregate([
  { '$lookup': { from: 'purchases', ... } },
  { '$addFields': { purchase_count: ... } },
  { '$sort': { purchase_count: -1 } },
  { '$limit': limit }
])
```

## Seed Data Stats

- **Total Events:** 1500
- **Categories:** 7 (concert, sports, theater, conference, workshop, festival, comedy)
- **Cities:** 20 major US cities
- **Date Range:** Next 180 days
- **Purchases:** ~4500 (30% of events have 1-20 purchases each)
- **Purchase Date Range:** Last 30 days

## GraphQL Endpoint

**URL:** `http://localhost:3000/graphql`
**Method:** POST
**Headers:** `Content-Type: application/json`

## Support & Troubleshooting

### Common Issues

1. **MongoDB not connected**
   - Check: `docker-compose ps` or `brew services list`
   - Fix: `docker-compose up mongodb` or `brew services start mongodb-community`

2. **No seed data**
   - Run: `bundle exec rake db:seed`

3. **Tests failing**
   - Expected! Tests are intentionally skipped (xit) until features are implemented
   - Uncomment tests (change `xit` to `it`) after implementing features

4. **GraphQL errors**
   - NotImplementedError is expected for unimplemented features
   - Check GraphQL controller and schema setup

### Verification Script
```bash
./bin/verify_setup
```

Checks:
- Ruby version
- Bundler installation
- MongoDB connection
- Seed data presence
- GraphQL schema configuration

## Time Allocation (1 hour total)

- **Setup & Verification:** 5 minutes
- **Feature 1:** 15-20 minutes
- **Feature 2:** 20-25 minutes (most important!)
- **Feature 3:** 15-20 minutes
- **Testing & Polish:** Remaining time

## Success Criteria

A successful submission should:
1. ✓ All 3 features implemented and working
2. ✓ Race condition handling in Feature 2
3. ✓ Proper MongoDB indexes
4. ✓ Tests uncommented and passing
5. ✓ Clean, readable code
6. ✓ Screen recording shows thought process

## Files Modified by Candidates (Typical)

- `app/graphql/types/query_type.rb` (Features 1 & 3)
- `app/graphql/mutations/purchase_tickets.rb` (Feature 2)
- `app/models/event.rb` (Add indexes)
- `spec/graphql/**/*_spec.rb` (Uncomment tests)
- Potentially new test files

## Notes for Maintainers

- This project uses Rails 8 conventions
- MongoDB Atlas Local provides better feature parity with production Atlas
- Seed data is deterministic but uses Faker for realistic variety
- All TODOs are marked with clear comments
- Tests are intentionally pending to avoid confusion
- Docker setup ensures consistent environments across candidates

## License

This assessment is proprietary and intended for candidate evaluation only.
