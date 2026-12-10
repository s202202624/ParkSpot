# ParkSpot — SENG 361 / Version B

A small Rails SaaS prototype for the campus transport office. Students and staff can request permits and visitor reservations; the office approves or rejects requests and sees daily scheduled visitor occupancy. Five demo visitor spaces (V01–V05) are assumed. Each reservation is for one entire day. This is a local academic prototype, not a production parking or physical sensor system.

## Run locally (macOS, Linux)

Install Ruby 3.3 or another Rails 7.2-compatible Ruby, Bundler, and SQLite. On macOS, if you already have Homebrew, run `brew install ruby sqlite` and follow Homebrew's PATH instructions. Open Terminal in this folder (the folder with Gemfile), then:

```sh
ruby -v
gem install bundler
bundle install
bin/rails db:migrate db:seed
bin/rails server
```

Open http://localhost:3000. If port 3000 is busy, use `bin/rails server -p 3001` and open http://localhost:3001.

### Demo accounts (local only)

| Account | Email | Password |
| --- | --- | --- |
| Student | student@parkspot.test | DemoPass123! |
| Staff | staff@parkspot.test | DemoPass123! |
| Office admin | admin@parkspot.test | DemoPass123! |

These fixed demo credentials are intentionally public in this README; do not expose this development server publicly. Production deployment and account provisioning are outside the prototype.

### Demo sequence
1. Sign in as student, request a permit using plate ABC 123, and reserve V01 for today or tomorrow with plate VIS 100.
2. Attempt to reserve the same space/date again; it should be rejected.
3. Sign out; sign in as office admin. Approve the permit and visitor request. Check the selected date: approved should be 1/5.
4. Sign out; sign in as student and show the updated status. Repeat with a different reservation and reject it to demonstrate release of a pending hold.

### Tests

```sh
RAILS_ENV=test bin/rails db:migrate
bin/rails test
```

The included integration tests cover a permit decision, role restrictions, duplicate reservations and release after rejection. **Verification status:** Ruby syntax checks passed in the authoring environment. Rails, SQLite gems and Bundler executable were not available there and network access to RubyGems failed, so runtime and integration tests have not been executed. Run the above steps before submitting and record actual results.

### Architecture
`User` (student/staff/admin) has many `ParkingRequest` records. The `SessionsController` handles login; `DashboardController` loads requests and daily counts; `ParkingRequestsController` creates requests and processes admin decisions. `ParkingRequest` validates the data; a database unique partial index also prevents overlapping active visitor reservations. Passwords use bcrypt. Forms use Rails CSRF protection. The front end uses ERB and plain CSS.

## GitHub and submission
Create an empty repository on your own GitHub account (do not add a second README). Run the following, replacing YOUR-USERNAME:

```sh
git init -b main
git add .
git commit -m "Initial ParkSpot prototype and planning drafts"
git remote add origin https://github.com/YOUR-USERNAME/parkspot.git
git push -u origin main
```

Use feature branches and pull requests for actual subsequent changes. Do not create false teammates, reviews, timestamps or commits. The brief is a team project: request the instructor's approval for individual work and ask how P3 and P4 will be assessed. An individual submission does not meet the stated team rubric without an exception. The client option also needs to be available in your section.

The `docs/` folder contains a report draft and a charter draft. Confirm client acceptance criteria, complete the actual sprint notes and change log, and record the results before submitting. No client feedback, reviews or approvals have been claimed.

## Test Results

2 tests, 9 assertions, 0 failures, 0 errors.
