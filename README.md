<p align="center">
  <img src="docs/icon.png" width="140" alt="Cashbook icon">
</p>

<h1 align="center">Cashbook</h1>

<p align="center">
  Your money, clear and simple.<br>
  A free personal finance app for Android and iPhone that works fully offline.
</p>

<p align="center">
  <img alt="Version 1.8" src="https://img.shields.io/badge/version-1.8-blue">
  <img alt="Android 8.0 and above" src="https://img.shields.io/badge/Android-8.0%2B-green">
  <img alt="MIT licence" src="https://img.shields.io/badge/licence-MIT-lightgrey">
  <img alt="Offline" src="https://img.shields.io/badge/offline-yes-blue">
</p>

<p align="center">
  <a href="https://github.com/chr1s8nn-lab/cashbook/releases/download/v1.8/Cashbook.apk"><b>Download Cashbook 1.8 APK for Android</b></a>
  ·
  <a href="https://github.com/chr1s8nn-lab/cashbook/releases">All releases</a>
</p>

![Cashbook feature poster](docs/feature.png)

Cashbook helps you see your full money picture in one place. Track cash, bank
accounts, cards, investments, loans and other assets or debts, record income
and expenses, plan budgets and savings goals, and keep an eye on bills. It
works fully offline, needs no account, and your data stays on your phone.

## Features

- Net worth per currency, with assets and debts shown separately. Different
  currencies are never mixed or converted with guessed rates.
- Accounts for Cash, Bank, Card, Investment, Crypto, Property, Vehicle, Loan,
  Other asset and Other debt, each with optional country, institution and
  balance, plus an account page showing its transactions.
- 169 currencies to choose from, with correct decimal places per currency.
- Income, expense and transfer entries with date, category, merchant or note
  and account. Every entry can be edited or deleted. Search and filter your
  entries anytime.
- Transfers between your own accounts, including transfers between different
  currencies where you type the amount received yourself.
- Monthly budgets by category with progress, amount remaining and an over
  budget warning.
- Savings goals with target, saved amount, optional target date, progress and
  an add money action.
- Recurring bills and income, weekly, monthly or yearly, with upcoming and
  overdue lists. Marking one paid or received can create the transaction for
  you and move the due date forward.
- Reports with a month selector, income, expenses, savings, saving rate,
  category spending, account balances and a net worth history chart.
- Backup export as JSON and transactions export as CSV through the phone
  share sheet, plus backup import by pasting text.
- A short opening tutorial with optional country and currency choice. You can
  skip it and open it again later.
- Optional sample data to explore the app, which can be cleared cleanly.
- Clean white interface with mild blue, five simple tabs: Home, Accounts, Add,
  Plan and Reports.

## Screenshots

The poster above shows the Cashbook style: a clear net worth card, account
balances, budgets and goals, and a big Add entry button, all in white with
mild blue. On the phone, Home shows your net worth and recent transactions,
Accounts lists everything you own and owe, Add records income, expenses and
transfers, Plan holds budgets, goals and bills, and Reports summarises each
month.

## Install on Android

1. Download `Cashbook.apk` from the
   [latest release](https://github.com/chr1s8nn-lab/cashbook/releases).
2. Open the file on your Android phone and allow install from your browser or
   file manager if Android asks.
3. Open Cashbook, follow the short tutorial or skip it, add your first
   account, and start recording.

Cashbook needs Android 8.0 or above. It asks for no permissions. When you
update to a newer version, install it over the old app without uninstalling,
so your data stays.

## Apple iPhone and iPad

An iPhone cannot install an APK, that is the Android package format. Apple
uses IPA packages, which can only be built and signed with Xcode on a Mac
using an Apple Developer account, so there is no IPA download here.

Two honest ways to use Cashbook on an iPhone:

1. **Add to Home Screen, no Mac needed.** The web version in the
   [`web`](web) folder is an installable web app. Open it in Safari from an
   HTTPS address, tap Share, then Add to Home Screen. It opens full screen
   with the Cashbook icon, works offline after the first load, and saves data
   on that phone. See [web/README.md](web/README.md).
2. **Build the native app with Xcode.** The complete iOS project source is in
   the [`ios`](ios) folder, SwiftUI with the same Cashbook interface bundled
   in, bundle id `com.christeen.cashbook`, version 1.8, fully offline with
   data in the app container. Open `ios/Cashbook.xcodeproj` on a Mac, choose
   your Apple ID team in Signing and Capabilities, and run it on your iPhone.
   A free Apple ID installs on your own phone with reinstall about every
   7 days. TestFlight or the App Store needs a paid Apple Developer account.
   See [ios/README.md](ios/README.md).

The Android app, the iPhone app and the web version each keep their own data.
Use backup export and import in Reports to move data between them.

## Database design

See [Database design](docs/database.md) for the schema diagram, tables and balance rules. Full SQL definitions are in [tables.sql](docs/tables.sql).

## Privacy

Cashbook is fully offline. There is no account, no server, no tracking and no
advertising. Your accounts, entries, budgets, goals and bills are saved only
on your phone. Backup files leave your phone only when you choose to share
them yourself.

## Build from source

You need a JDK 17 and the Android SDK with build tools 34.0.0 and the
Android 34 platform.

```bash
export JAVA_HOME=/path/to/jdk17
export ANDROID_HOME=/path/to/android-sdk
./build.sh
```

The build script compiles the Java source and the web interface in
`assets/index.html`, then signs the APK. On first run it creates a local
signing key for you. Keep that key safe and never commit it. The finished
file is `Cashbook.apk` in this folder.

For iPhone, open `ios/Cashbook.xcodeproj` in Xcode on a Mac. See
[ios/README.md](ios/README.md). The web version in `web/` needs only static
HTTPS hosting.

Run the tests with Node:

```bash
node tests/logic.test.js
node tests/dom-smoke.test.js
```

## Roadmap

- Easier backup and restore with a file picker.
- Optional cloud backup for people who want it.
- Investment holdings with quantities, not only balances.
- More report charts and yearly summaries.
- Home screen widget for balance and quick add.

## Honest limits

Cashbook has no bank sync, live prices, exchange rates or cloud backup.
Balances are typed by hand, and investment and crypto accounts track balance
only, not holdings or prices. This keeps the app simple, private and fully
offline.

## Contributing

Issues and pull requests are welcome. Please read
[CONTRIBUTING.md](CONTRIBUTING.md) first.

## Licence

Cashbook is free and open source under the [MIT licence](LICENSE).

## Author

Made by Christeen Antony, [chr1s8nn-lab on GitHub](https://github.com/chr1s8nn-lab).
