# Getting Started - Quick Guide

## You Are: A Candidate

### ⚠️ FIRST: START YOUR SCREEN RECORDING! ⚠️

**NO RECORDING = NO EVALUATION (Your work will be rejected)**

Record your screen (audio optional). We want to see your REAL work process, not a perfect performance.

---

**Start here in this order:**

1. **Setup (5 minutes)**
   ```bash
   # Using Docker (recommended)
   docker-compose up -d
   docker-compose exec rails bundle exec rake db:seed
   docker-compose exec rails ./bin/verify_setup

   # OR Local
   bundle install
   brew services start mongodb-community
   bundle exec rake db:seed
   ./bin/verify_setup
   bundle exec rails server
   ```

2. **Read Documentation (10 minutes)**
   - Read [README.md](README.md) completely
   - Keep [QUICKSTART.md](QUICKSTART.md) open while coding

3. **Start Recording**
   - Record your screen and audio
   - Explain your thinking out loud

4. **Implement Features (1 hour)**
   - Feature 1: Event Listings (15-20 min)
   - Feature 2: Ticket Purchase (20-25 min) ← MOST IMPORTANT
   - Feature 3: Popular Events (15-20 min)

5. **Test Your Work**
   ```bash
   bundle exec rspec
   ```

6. **Submit (BOTH required)**
   - ✅ Screen recording (verify it plays!)
   - ✅ Code repository
   - **Without recording = Automatic rejection**

---

## You Are: An Evaluator/Corrector

**Preparation:**

1. **Before Distributing to Candidates**
   - Follow [SETUP_CHECKLIST.md](SETUP_CHECKLIST.md)
   - Verify all checks pass
   - Test Docker setup

2. **Understand Grading**
   - Read [EVALUATOR_GUIDE.md](EVALUATOR_GUIDE.md)
   - Review scoring rubric (100 points)
   - Understand what "excellent" looks like

3. **Distribute**
   - Share repository with candidates
   - Provide [README.md](README.md) as starting point

**Evaluation Process:**

1. **Watch Recording (30-40 min)**
   - Observe problem-solving approach
   - Note how they use AI tools
   - Check if they explain thinking

2. **Review Code (20-30 min)**
   - Use [EVALUATOR_GUIDE.md](EVALUATOR_GUIDE.md) rubric
   - Score each feature
   - Check for race condition handling

3. **Test Implementation (10-15 min)**
   - Run their code
   - Test edge cases
   - Verify race condition handling

4. **Score and Decide**
   - Total: /100 points
   - Use rubric consistently
   - Provide feedback

---

## You Are: Maintaining This Assessment

**Understanding the System:**

1. **Read Technical Docs**
   - [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) - Architecture
   - [DOCS_INDEX.md](DOCS_INDEX.md) - Documentation map

2. **Verify Setup**
   - [SETUP_CHECKLIST.md](SETUP_CHECKLIST.md)
   - Test on fresh environment

3. **Update Documentation**
   - Keep all docs in sync
   - Update rubric if features change
   - Test all example code

---

## Quick Command Reference

### Setup
```bash
# Docker
docker-compose up -d

# Local
bundle install
bundle exec rake db:seed
```

### Development
```bash
# Start server
bundle exec rails server

# Run tests
bundle exec rspec

# Rails console
bundle exec rails console

# Verify setup
./bin/verify_setup
```

### Database
```bash
# Seed data
bundle exec rake db:seed

# Drop and reseed
bundle exec rake db:drop db:seed

# Check data
bundle exec rails runner "puts Event.count"
```

### Docker
```bash
# Start services
docker-compose up -d

# View logs
docker-compose logs -f rails

# Execute commands
docker-compose exec rails bundle exec rake db:seed
docker-compose exec rails bundle exec rspec

# Stop services
docker-compose down
```

---

## File Structure Overview

```
backend-test/
├── README.md              ← START HERE (Candidates)
├── EVALUATOR_GUIDE.md    ← START HERE (Evaluators)
├── QUICKSTART.md         ← Quick reference
├── PROJECT_SUMMARY.md    ← Technical overview
├── SETUP_CHECKLIST.md    ← Pre-distribution check
├── DOCS_INDEX.md         ← Documentation navigation
├── GETTING_STARTED.md    ← This file
│
├── app/
│   ├── models/           ← Event, Purchase models
│   ├── graphql/
│   │   ├── mutations/    ← Feature 2 (purchase_tickets.rb)
│   │   └── types/        ← Features 1 & 3 (query_type.rb)
│   └── controllers/
│
├── spec/                 ← Tests (to be uncommented)
├── db/seeds.rb          ← 1500 events + purchases
├── docker-compose.yml   ← Docker setup
└── bin/verify_setup     ← Setup verification
```

---

## The 3 Features (Summary)

### Feature 1: Event Listings ⭐
- Query with filters
- Pagination
- **Key:** Add MongoDB indexes

### Feature 2: Ticket Purchase ⭐⭐⭐ CRITICAL
- Atomic ticket updates
- **Key:** Prevent race conditions
- **This is worth 40% of the grade**

### Feature 3: Popular Events ⭐⭐
- Rank by recent purchases
- **Key:** Use aggregation pipeline

---

## Support

**Candidates:** Questions during setup? Ask your evaluator.

**Evaluators:** Issues with assessment? Check [SETUP_CHECKLIST.md](SETUP_CHECKLIST.md)

**Maintainers:** Need to update? Follow [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)

---

## Quick Links

- **Full Instructions:** [README.md](README.md)
- **Fast Reference:** [QUICKSTART.md](QUICKSTART.md)
- **Grading Rubric:** [EVALUATOR_GUIDE.md](EVALUATOR_GUIDE.md)
- **Tech Details:** [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md)
- **All Docs:** [DOCS_INDEX.md](DOCS_INDEX.md)

---

**Good luck!** 🚀
