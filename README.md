# 🛡️ ScamShield LK

A Ruby on Rails app that checks suspicious messages and links for common scam signs, in English and Sinhala.

## Features
- Weighted risk score out of 100 (Low, Medium, High)
- English and Sinhala scam phrase detection
- Link analysis: shorteners, IP addresses, look-alike brand domains and more
- Highlights suspicious words and gives safety advice
- Messages are not stored in a database and are filtered from logs

## Tech Stack
Ruby, Ruby on Rails 8.1, HTML, CSS, Minitest, GitHub Actions

## Run Locally
```bash
bundle install
bin/rails server
```
Then open http://localhost:3000

## Run Tests
```bash
bin/rails test
```

## Limitations
This is a rule-based guide, not a guarantee. It can miss scams or flag genuine messages, such as a bank reminding you not to share your OTP.

## Author
Heshanthi Prasangika
