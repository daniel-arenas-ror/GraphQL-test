# Backend Assessment - Evaluator Guide

This guide helps you evaluate candidates' submissions objectively and consistently.

## Assessment Philosophy

This assessment is designed to evaluate:
1. **Problem-solving approach** (observed via screen recording) - **MOST IMPORTANT**
2. **Scalability awareness** (handling high volume and concurrency)
3. **Code quality** (readability, testing, error handling)
4. **AI tool usage** (how they leverage and verify AI-generated code)
5. **Time management** (prioritization under pressure)

**Key Point:** We care MORE about HOW they work than the final code quality. The recording shows their real methodology, which is more valuable than perfect code.

---

## ⚠️ MANDATORY RECORDING REQUIREMENT ⚠️

**BEFORE evaluating any submission:**

1. ✅ **Verify recording exists** - If no recording → REJECT immediately (do not review code)
2. ✅ **Verify it's complete** - Must show entire session from start to finish
3. ✅ **Check for authenticity** - Should show real work process (mistakes, debugging, thinking)

**Reject without evaluation if:**
- ❌ No recording provided
- ❌ Recording is clearly edited or heavily cut
- ❌ Recording doesn't show the actual coding process
- ❌ Recording shows only final results without the work process

**Remember:** Even perfect code should be rejected without a proper recording. The recording is NON-NEGOTIABLE.

**Note:** Audio is optional - evaluate based on what you see on screen.

---

## Evaluation Process

### 1. Watch the Recording FIRST (30-40 minutes)

**This is the most important part of the evaluation.** Watch for authentic work methodology.

**What We Want to See (Positive Signals):**
- **Authentic process:** Shows their real workflow, including mistakes
- **Visible reasoning:** Can see their thought process through their actions (searching docs, trying solutions, etc.)
- **Problem-solving:** Shows how they debug and fix issues
- **Research approach:** How they use docs, Google, Stack Overflow, AI tools
- **Understanding:** Verifies and understands AI-generated code (doesn't blindly copy)
- **Planning:** Thinks about edge cases and scalability upfront
- **Testing:** Tests code frequently during development
- **Practical decisions:** Makes pragmatic choices under time pressure

**Red Flags (But understandable):**
- Gets stuck (this is OK if they show problem-solving)
- Makes mistakes (this is OK if they fix them)
- Asks AI for help (this is OK if they understand the output)
- Doesn't finish everything (this is OK if they prioritized well)

**Serious Red Flags (Score down):**
- **Blindly copies AI code** without verifying or testing
- **Ignores requirements** or rushes without reading
- **No testing** at all
- **Polished performance** that seems rehearsed (we want authenticity!)
- **Pretends to know** everything (no research/documentation visible)
- **Heavy editing** of the recording to hide the work process

### 2. Review the Code (20-30 minutes)

Use the rubric below to score each feature.

### 3. Test the Implementation (10-15 minutes)

Run their code:
```bash
bundle install
bundle exec rake db:seed
bundle exec rspec
bundle exec rails server
```

Test the GraphQL endpoints manually with edge cases.

---

## Scoring Rubric

**Total Points: 105**
- Feature 1: 25 points
- Feature 2: 40 points
- Feature 3: 20 points
- General Code Quality: 10 points
- **Process & Communication: 10 points** (recording-based)

### Feature 1: Event Listings with Filtering (25 points)

#### Functionality (12 points)
- [ ] **5 pts:** Query returns events successfully
- [ ] **3 pts:** All filters work (category, city, date range)
- [ ] **2 pts:** Pagination works correctly
- [ ] **2 pts:** Handles empty results gracefully

#### Performance & Scalability (8 points)
- [ ] **4 pts:** Added appropriate MongoDB indexes
  - Excellent: Compound indexes for common filter combinations
  - Good: Individual indexes on filterable fields
  - Poor: No indexes
- [ ] **2 pts:** Query construction is efficient (uses Mongoid chainable queries)
- [ ] **2 pts:** Pagination limits results (doesn't load all events into memory)

#### Code Quality (5 points)
- [ ] **2 pts:** Clean, readable code
- [ ] **2 pts:** Tests pass (uncommented provided tests)
- [ ] **1 pt:** Error handling for invalid inputs

**Bonus (+2):** Implements cursor-based pagination instead of offset

---

### Feature 2: Ticket Purchase with Availability (40 points)

**This is the most critical feature** - it tests understanding of concurrency and data consistency.

#### Functionality (15 points)
- [ ] **5 pts:** Purchase creates Purchase record successfully
- [ ] **5 pts:** Updates event's available_tickets correctly
- [ ] **3 pts:** Validates ticket availability before purchase
- [ ] **2 pts:** Returns appropriate errors (not enough tickets, invalid event, etc.)

#### Race Condition Handling (15 points)

**This is THE critical test.**

- [ ] **15 pts:** Prevents overbooking under concurrent load
  - **Excellent (13-15 pts):** Uses atomic operation (`find_and_modify` or `findOneAndUpdate` with conditions) OR MongoDB transaction with proper isolation
  - **Good (8-12 pts):** Uses MongoDB transaction but may have minor issues
  - **Poor (0-7 pts):** Uses read-then-write pattern (race condition possible)
  - **Fail (0 pts):** No concurrency handling

**How to Test:**
```ruby
# Run this in Rails console to test race condition handling
event = Event.first
threads = 10.times.map do
  Thread.new do
    # Try to buy last ticket simultaneously
    # mutation logic here
  end
end
threads.each(&:join)

# Check if event is overbooked
event.reload
puts event.available_tickets # Should never be negative!
```

#### Code Quality (10 points)
- [ ] **3 pts:** Code is clean and well-organized
- [ ] **3 pts:** Tests pass (uncommented provided tests)
- [ ] **2 pts:** Proper error handling and validation
- [ ] **2 pts:** Transaction/atomic operation is correctly implemented

**Red Flags (deduct points):**
- Using `sleep` or `retry` as the solution (-10 pts)
- Ignoring race condition entirely (-15 pts)
- Complex, hard-to-understand solution that could be simpler (-3 pts)

---

### Feature 3: Popular Events Ranking (20 points)

#### Functionality (10 points)
- [ ] **5 pts:** Returns events ranked by popularity
- [ ] **3 pts:** Correctly filters purchases by date range (last N days)
- [ ] **2 pts:** Respects limit parameter

#### Performance & Scalability (7 points)
- [ ] **4 pts:** Efficient query implementation
  - **Excellent:** MongoDB aggregation pipeline
  - **Good:** Counter cache or pre-computed field
  - **Poor:** N+1 queries or loading all purchases into memory
- [ ] **3 pts:** Considers caching or performance optimization

#### Code Quality (3 points)
- [ ] **2 pts:** Clean, readable code
- [ ] **1 pt:** Written or uncommented tests

**Bonus (+3):** Implements caching with expiration (Redis, Rails cache, etc.)

---

### General Code Quality (10 points)

- [ ] **3 pts:** Consistent coding style
- [ ] **3 pts:** Meaningful variable/method names
- [ ] **2 pts:** Comments explaining complex or scalability-related decisions
- [ ] **2 pts:** No obvious security issues (injection attacks, exposed credentials, etc.)

---

### Process & Communication (10 points)

**Based on screen recording - This section is CRITICAL**

- [ ] **3 pts:** Shows authentic work methodology (not a rehearsed performance)
- [ ] **3 pts:** Visible thought process through actions (searching docs, trying solutions, debugging)
- [ ] **2 pts:** Demonstrates how they research and solve problems (docs, AI, debugging visible)
- [ ] **1 pt:** Tests code before moving to next feature
- [ ] **1 pt:** Uses AI tools thoughtfully (validates/understands code, doesn't blindly copy)

**Deduct points for:**
- Clearly rehearsed or heavily edited recording (-3 pts)
- No problem-solving shown (everything works first try suspiciously) (-2 pts)
- Jumps to final solution without showing the work process (-2 pts)

---

## Scoring Interpretation

### 95-105: Excellent ⭐⭐⭐
**Strong hire.** Demonstrates senior-level understanding of scalability, concurrency, and best practices. Shows authentic, effective work process.

**Characteristics:**
- Correctly handles race conditions with atomic operations
- Proactively adds indexes
- Clean, well-tested code
- Shows architectural thinking
- **Recording shows mature problem-solving and authentic process**

### 80-94: Good ⭐⭐
**Solid hire.** Good technical skills, maybe lacks some advanced concurrency knowledge but can learn quickly. Solid work methodology.

**Characteristics:**
- Implements all features successfully
- May use transactions instead of atomic ops (works but less optimal)
- Tests most scenarios
- Code is readable and maintainable
- **Recording shows thoughtful approach and learning ability**

### 65-79: Acceptable ⭐
**Conditional hire.** Has basic skills but needs mentoring on scalability and concurrency. Work process needs refinement.

**Characteristics:**
- Gets features working but misses race condition handling
- May skip performance optimizations
- Limited testing
- Could improve code organization
- **Recording shows effort but may lack depth in problem-solving**

### Below 65: Not Recommended
**Needs more experience.** Lacks fundamental understanding of concurrent systems or lacks proper work methodology.

**Characteristics:**
- Doesn't handle race conditions
- No indexes or performance considerations
- Significant bugs or incomplete features
- Poor code quality
- **Recording shows rushed work, no planning, or poor problem-solving**

**Note:** Scoring thresholds have been adjusted for 105 total points (10 points added for Process & Communication).

---

## Common Excellent Solutions

### Feature 1: Events Query
```ruby
def events(filters: {}, limit: 20, offset: 0)
  query = Event.all
  query = query.where(category: filters[:category]) if filters[:category]
  query = query.where(city: filters[:city]) if filters[:city]
  query = query.gte(date: filters[:date_from]) if filters[:date_from]
  query = query.lte(date: filters[:date_to]) if filters[:date_to]
  query.skip(offset).limit(limit)
end

# In Event model:
index({ category: 1, city: 1, date: 1 })
```

### Feature 2: Purchase Mutation (ATOMIC APPROACH - BEST)
```ruby
def resolve(event_id:, customer_email:, customer_name:, quantity:)
  # Use atomic findAndModify to decrement tickets only if available
  event = Event.collection.find_one_and_update(
    {
      _id: BSON::ObjectId(event_id),
      available_tickets: { '$gte': quantity }
    },
    { '$inc': { available_tickets: -quantity } },
    return_document: :after
  )

  if event.nil?
    return { purchase: nil, errors: ['Not enough tickets available'] }
  end

  # Create purchase
  purchase = Purchase.create!(
    event_id: event_id,
    customer_email: customer_email,
    customer_name: customer_name,
    quantity: quantity,
    total_price: quantity * event['price']
  )

  { purchase: purchase, errors: [] }
rescue => e
  { purchase: nil, errors: [e.message] }
end
```

### Feature 3: Popular Events (AGGREGATION APPROACH - BEST)
```ruby
def popular_events(limit: 10, days: 7)
  cutoff_date = days.days.ago

  Event.collection.aggregate([
    {
      '$lookup': {
        from: 'purchases',
        localField: '_id',
        foreignField: 'event_id',
        as: 'recent_purchases'
      }
    },
    {
      '$addFields': {
        purchase_count: {
          '$size': {
            '$filter': {
              input: '$recent_purchases',
              cond: { '$gte': ['$$this.created_at', cutoff_date] }
            }
          }
        }
      }
    },
    { '$sort': { purchase_count: -1 } },
    { '$limit': limit }
  ]).map { |doc| Event.new(doc) }
end
```

---

## Red Flags to Watch For

### Critical Issues
1. **Race condition ignored** - Candidate uses read-then-write pattern
2. **No testing** - Skips all tests completely
3. **Copy-paste without understanding** - Can't explain their own code
4. **No error handling** - Code crashes on invalid inputs
5. **Security issues** - Doesn't validate inputs, potential injection risks

### Concerning Patterns
1. Loading entire collections into memory
2. No database indexes
3. N+1 query problems
4. Overly complex solutions for simple problems
5. No comments on non-obvious design decisions

---

## Interview Follow-Up Questions

Based on their implementation, ask:

### If they handled race conditions well:
- "What other approaches did you consider for handling concurrent purchases?"
- "How would you handle this if using a different database (PostgreSQL, Redis)?"
- "At what scale would your current solution need to change?"

### If they missed race conditions:
- "What happens if 1000 users try to buy tickets at the exact same time?"
- "Walk me through the execution of two concurrent purchase requests"
- "How would you test for race conditions?"

### For everyone:
- "How would you monitor the performance of these queries in production?"
- "What would you cache and why?"
- "How would you handle API rate limiting for the purchase endpoint?"

---

## Final Recommendation Template

```
Candidate: [Name]
Score: [X]/100
Recommendation: [Strong Hire / Hire / Maybe / No Hire]

Strengths:
-
-

Areas for Improvement:
-
-

Key Observations from Recording:
-
-

Decision: [Proceed to next round / Pass]
```

---

## Questions?

If you're unsure about scoring a particular implementation, consider:
1. Does it work correctly?
2. Would it work under load?
3. Is it maintainable?
4. Does it show understanding of the underlying concepts?

When in doubt, test it with concurrent requests and large datasets.
