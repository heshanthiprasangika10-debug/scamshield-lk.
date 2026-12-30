# 🛡️ ScamShield LK

A web app that checks suspicious messages and links for common scam warning signs.

## Features
- Detects requests for OTP, PIN or password
- Detects fake prize and urgency wording
- Flags shortened and unsecured links
- Shows a Low, Medium or High risk level

## Tech Stack
Ruby 3.4, Ruby on Rails 8.1, HTML, CSS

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
This is a rule-based checker for English keywords. A low risk result does not mean a message is safe.

## Author
Heshanthi Prasangika