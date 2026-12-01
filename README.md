 <div align="center">

<img src="assets/branding/app_icon.png" width="120" alt="Worth application icon" />

# Worth.

### Make every rupee count.

A thoughtful, local-first personal finance companion designed to help you understand your money, build better financial habits, and make more intentional spending decisions.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=flat-square&logo=android&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-A8E6CF?style=flat-square)
[![Download APK](https://img.shields.io/badge/Download-Android_APK-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://github.com/SohamPadalkar/Worth/releases/tag/v0.1.0-alpha)
![Version](https://img.shields.io/badge/Version-0.1.0--alpha-A8E6CF?style=flat-square)
![Tests](https://img.shields.io/badge/Tests-53%20passed-brightgreen?style=flat-square)
[![Worth CI](https://github.com/SohamPadalkar/Worth/actions/workflows/ci.yml/badge.svg)](https://github.com/SohamPadalkar/Worth/actions/workflows/ci.yml)

[Features](#features) · [Screenshots](#screenshots) · [Architecture](#architecture) · [Getting Started](#getting-started) · [Roadmap](#roadmap)

</div>

---

## Why Worth?

Managing money shouldn't feel like maintaining a spreadsheet.

Most expense trackers focus on telling you where your money went. Worth aims to go further by helping you understand where your money is going, how much you can afford to spend, and whether your financial decisions align with your goals.

Worth is built around three principles:

- **Awareness:** Understand your financial position at a glance.
- **Intentionality:** Make informed decisions before spending.
- **Ownership:** Keep your financial data under your control.

No mandatory accounts. No required cloud services. No subscription required for the current features.

Just you and your money.

## Screenshots

<div align="center">
  <img src="docs/dashboard.png" width="30%" alt="Dashboard" />
  <img src="docs/activity.png" width="30%" alt="Transaction activity" />
  <img src="docs/wallet.png" width="30%" alt="Wallet" />
</div>

<div align="center">
  <img src="docs/plan.png" width="30%" alt="Financial planning" />
  <img src="docs/insights.png" width="30%" alt="Financial insights" />
  <img src="docs/settings.png" width="30%" alt="Settings" />
</div>

## Download Worth

Worth is currently available for Android as an early alpha release.

| Platform | Availability |
|---|---|
| Android | Available — v0.1.0-alpha |
| iOS | Planned |
| Windows | Planned |

**[Download Worth for Android](https://github.com/SohamPadalkar/Worth/releases/tag/v0.1.0-alpha)**

### Installation

1. Visit the release page.
2. Download the APK from the Assets section.
3. Open the downloaded APK on your Android device.
4. Allow installation from the relevant source if prompted.
5. Launch Worth and start tracking your finances.

No account registration, subscription or API key is required.

> **Alpha notice:** Worth is currently in early testing. Bugs and unexpected behavior may occur. Maintain regular backups of your financial records.

Found a bug or have a suggestion? [Open an issue](https://github.com/SohamPadalkar/Worth/issues).

[View all releases](https://github.com/SohamPadalkar/Worth/releases)

## Features

### Financial Dashboard

- Consolidated account balances.
- Monthly income and expense overview.
- Interactive cash flow and spending charts.
- Category-wise spending breakdown.
- Month-to-date spending comparisons.
- Recent transactions and actionable insights.

### Transaction Management

- Record income, expenses and transfers.
- Edit and delete existing transactions.
- Categorize transactions.
- Search and filter transaction history.
- View daily and monthly financial activity.

### Multi-account Wallet

Manage cash, bank accounts, digital wallets, credit cards and investment accounts in one place.

Transfers between accounts are handled separately from income and expenses to avoid double-counting cash flow.

### Smart Omnibox

Record transactions using natural language.

For example:

```
Spent 120 on lunch
Received 3000 allowance
Paid 250 for travel yesterday
Transfer 500 from bank to cash
```

Worth uses an on-device, rule-based parser to extract transaction details and prefill the transaction editor for review.

No external AI service or API key is required.

### Budget Planning

- Monthly spending budgets.
- Category-specific budgets.
- Budget utilization tracking.
- Spending velocity and ideal spending pace.
- Budget threshold warnings.
- Estimated daily safe-to-spend allowance.

The safe-to-spend estimate considers remaining monthly budget, recorded liquid balances, reserved savings and remaining calendar days.

### Savings Goals

- Create personalized financial goals.
- Track contributions and progress.
- Reserve money toward future purchases.
- Estimate required savings.
- Identify savings shortfalls.

Savings reservations are tracked independently from actual expenses.

### Purchase Simulator

Understand the potential impact of a purchase before making it.

Simulate how a purchase could affect:

- Remaining monthly budget.
- Available liquid funds.
- Reserved savings.
- Daily spending allowance.

Simulations do not modify actual financial records.

### Financial Insights

Worth generates deterministic, on-device insights based on recorded financial activity.

Insights include:

- Spending patterns.
- Budget deviations.
- Cash flow surplus or deficit.
- Category concentration.
- Savings progress and shortfalls.

### Data Ownership

- Local SQLite database.
- JSON backup and restore.
- CSV transaction export.
- No mandatory registration.
- No required backend.

### Personalized Experience

- Dark, light and system themes.
- Persistent appearance preferences.
- Glass-inspired interface.
- Native Android launcher icon and splash screen.
- Haptic feedback.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Application framework |
| Dart | Programming language |
| Riverpod | Reactive state management |
| Drift | Type-safe relational database access |
| SQLite | Local data persistence |
| GoRouter | Application navigation |
| FL Chart | Financial data visualization |
| SharedPreferences | Persistent application preferences |
| Kotlin / Gradle | Android platform and build configuration |
| Flutter Test | Automated testing |

## Architecture

Worth uses a feature-oriented architecture with separated presentation, state management, financial domain logic and persistence layers.

```
Flutter UI
    |
Riverpod Providers
    |
Repositories & Financial Services
    |
Drift ORM
    |
SQLite Database
```

Financial calculations are performed locally.

Monetary values are stored as integers in paise rather than floating-point currency values, reducing precision errors in financial calculations.

### Project Structure

```
lib/
├── app/
├── core/
│   ├── analytics/
│   ├── constants/
│   ├── database/
│   ├── services/
│   ├── theme/
│   └── utils/
├── features/
│   ├── accounts/
│   ├── budgets/
│   ├── dashboard/
│   ├── goals/
│   ├── insights/
│   ├── omnibox/
│   ├── settings/
│   ├── simulator/
│   └── transactions/
├── shared/
│   └── widgets/
└── main.dart

assets/
docs/
test/
android/
```

## Getting Started

### Prerequisites

- Flutter SDK compatible with the project's SDK constraints.
- Dart SDK.
- Android SDK.
- Android Studio or Visual Studio Code.
- Git.
- Android device or emulator.

### Installation

Clone the repository:

```bash
git clone https://github.com/SohamPadalkar/Worth.git
cd Worth
```

Install dependencies:

```bash
flutter pub get
```

Generate database code if required:

```bash
dart run build_runner build
```

Run the application:

```bash
flutter run
```

### Build an APK

To build a development APK:

```bash
flutter build apk --debug
```

A signed release build requires your own Android signing configuration.

Release signing credentials are intentionally excluded from this repository.

## Testing

Worth currently has 53 passing automated tests covering:

- Monetary parsing and precision.
- Transaction repository behavior.
- Account balance calculations.
- Transfer handling.
- Budget spending pace.
- Natural-language transaction parsing.
- Purchase simulation.
- Persistent theme preferences.

Run the test suite:

```bash
flutter test --reporter expanded
```

Run static analysis:

```bash
flutter analyze
```

## Privacy

Worth is designed to operate locally without requiring users to upload their financial information to a server.

Financial records are stored in the application's local database. Users can export their records through JSON backups and CSV files.

Exported files are not currently encrypted by Worth. Users should store them securely.

Read the [Privacy Policy](PRIVACY.md) for more information.

## Current Status

**Version 0.1.0 — Alpha**

Worth is currently undergoing personal-use testing on Android.

The initial release focuses on validating core financial workflows, improving reliability and identifying opportunities to reduce friction in everyday expense tracking.

Known limitations:

- INR is currently the supported currency.
- Monthly budgets follow calendar months.
- Upcoming bills are not yet included in safe-to-spend estimates.
- Cloud synchronization is not currently implemented.
- Backup restoration and database migration testing require additional coverage.

Worth provides informational financial estimates and is not a substitute for professional financial advice.

## Roadmap

### V0.1 — Financial Foundation

- [x] Multi-account management
- [x] Income, expenses and transfers
- [x] Financial dashboard
- [x] Budget planning
- [x] Savings goals
- [x] Purchase simulator
- [x] Smart Omnibox
- [x] Financial insights
- [x] Themes and preferences
- [x] Backup, restore and CSV export
- [x] Android release build
- [ ] Extended personal-use testing

### Future Development

- Recurring transactions and bill reminders.
- Improved transaction capture.
- Voice-based expense recording.
- Receipt scanning.
- Optional UPI transaction assistance.
- Custom budget cycles.
- Advanced financial reports.
- Biometric application protection.
- Encrypted backups.
- Optional synchronization.
- Additional platform support.

See [ROADMAP.md](ROADMAP.md) for the evolving development plan.

## Contributing

Contributions, bug reports, design suggestions and feature ideas are welcome.

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before submitting a pull request.

For security-related issues, refer to [SECURITY.md](SECURITY.md).

## License

Worth is intended to be distributed under the MIT License.

See [LICENSE](LICENSE) for details.

## Author

Developed by [Soham Padalkar](https://github.com/SohamPadalkar).

Built as an exploration of thoughtful product design, financial engineering and privacy-conscious software development.

---

<div align="center">

**Your money. Your decisions. Your Worth.**

Make every rupee count.

</div>