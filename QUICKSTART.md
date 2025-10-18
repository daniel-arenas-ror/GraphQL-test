# Quick Start Guide (5 minutes)

## ⚠️ BEFORE ANYTHING ELSE ⚠️

### START YOUR SCREEN RECORDING NOW!

**NO RECORDING = AUTOMATIC REJECTION**

- Record your screen (audio optional but encouraged)
- Start recording BEFORE setup
- Show your REAL work process (not a performance)
- Don't edit the recording
- We want authenticity, not perfection

---

## Setup (Choose one method)

### Docker (Easiest)
```bash
docker-compose up -d
docker-compose exec rails bundle exec rake db:seed
docker-compose exec rails ./bin/verify_setup
```

### Local
```bash
bundle install
# Start MongoDB (brew services start mongodb-community OR docker)
bundle exec rake db:seed
./bin/verify_setup
bundle exec rails server
```

## Your Tasks (1 hour)

### Before You Start
- [ ] **VERIFY YOUR RECORDING IS RUNNING** (screen capture)
- [ ] Open `README.md` for full requirements
- [ ] Verify GraphQL endpoint: `http://localhost:3000/graphql`

**Recording reminder:** We're evaluating your PROCESS, not just the code. Show us how you really work!

### Feature 1: Event Listings (15-20 min)
**File:** `app/graphql/types/query_type.rb`

Implement `events` query with:
- Filters: category, city, date range
- Pagination
- **Performance:** Add MongoDB indexes!

**Test:** Uncomment tests in `spec/graphql/queries/events_query_spec.rb`

---

### Feature 2: Ticket Purchase (20-25 min) ⚠️ MOST IMPORTANT
**File:** `app/graphql/mutations/purchase_tickets.rb`

Implement `resolve` method with:
- Availability check
- Atomic ticket update
- **CRITICAL:** Handle race conditions (concurrent purchases)

**Think:** What if 100 users buy the last ticket simultaneously?

**Test:** Uncomment tests in `spec/graphql/mutations/purchase_tickets_spec.rb`

---

### Feature 3: Popular Events (15-20 min)
**File:** `app/graphql/types/query_type.rb`

Implement `popular_events` query:
- Rank by recent purchases (last N days)
- Efficient at scale
- Consider: Aggregation? Caching? N+1 queries?

**Test:** Write your own tests

---

## Tips

1. **Read requirements carefully** before coding
2. **Think about scale** (1500+ events in DB)
3. **Test frequently** (`bundle exec rspec`)
4. **Explain your thinking** out loud for the recording
5. **AI is allowed** but understand what you're using!

## Common Gotchas

- Forgetting database indexes
- Not handling race conditions in Feature 2
- N+1 query problems in Feature 3
- Skipping tests

## When Done

### Submission Requirements (ALL mandatory)

1. ✅ **Stop recording** and verify it saved properly
2. ✅ **Check recording plays** before submitting
3. ✅ Run `bundle exec rspec` one final time
4. ✅ Commit your code (squashing is fine)
5. ✅ **Submit BOTH:**
   - Screen recording (MP4/MOV or similar)
   - Code repository

**⚠️ CRITICAL:** No recording = Automatic rejection (even if code is perfect)

---

**Need help?** Check `README.md` for detailed requirements and examples.

**Remember:** We want to see your REAL work process, not a perfect performance!

**Good luck!** 🚀
