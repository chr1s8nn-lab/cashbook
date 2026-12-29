# Contributing to Cashbook

Thank you for your interest in Cashbook. Contributions are welcome.

## Ways to help

- Report a bug with clear steps to reproduce it.
- Suggest a feature and explain how it helps daily money tracking.
- Improve wording, documentation or translations.
- Send a pull request with a fix or a small improvement.

## Before you start

- Keep the app simple, pleasant and easy to use on a phone.
- Keep it fully offline. Cashbook must never need an account or a server.
- Never mix currencies or guess exchange rates.
- Every entry must stay editable.
- Do not add permissions unless there is a very strong reason.
- Never commit a signing key, a keystore password or personal data.

## Running the tests

```bash
node tests/logic.test.js
node tests/dom-smoke.test.js
```

Please make sure both pass before opening a pull request, and add a test when
you change money calculations.

## Pull requests

Keep each pull request focused on one change. Describe what changed, why, and
how you tested it. Screenshots help a lot for interface changes.
