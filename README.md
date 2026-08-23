# FLOOSY

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/BLoC-8A2BE2?style=for-the-badge" alt="BLoC" />
  <img src="https://img.shields.io/badge/version-1.0.0-1A1A1A?style=for-the-badge" alt="Version" />
</p>

<p align="center">
  <strong>Best way to manage your finances</strong><br />
  A personal expense tracker for income, spending, budgets, and reports — with English and Arabic support.
</p>

<p align="center">
  <a href="#about-the-project">About</a> •
  <a href="#key-features">Features</a> •
  <a href="#tech-stack">Tech Stack</a> •
  <a href="#screens--modules">Screens</a> •
  <a href="#getting-started">Setup</a> •
  <a href="#academic-credit">Academic Credit</a>
</p>

---

## About the Project

**FLOOSY** is a cross-platform Flutter app that helps you see where your money goes. You sign in, add income and expenses, set a monthly budget, and review charts by category and time period.

Each signed-in user has their own data. Transactions, budget, and profile name are stored on the device and synced to Firebase, so the same account stays consistent across sessions. Preferences such as language, currency, and dark mode are saved locally.

The app is designed as a complete product flow: splash → authentication → home dashboard, with a center **Add** button and four main tabs.

---

## Key Features

- **Email authentication** — sign up, log in, and reset a forgotten password through Firebase Auth
- **Personal dashboard** — current balance, total income, total expenses, and the latest five transactions
- **Add income or expense** — title, amount, date, and a category (Food, Salary, Transport, and more)
- **Transaction list** — filter by All, Income, or Expense
- **Reports** — pie or bar charts, income vs expense, All time / This month / This week, and sort by newest or amount
- **Budget tracker** — set a spending limit; status moves from On Track → Near Limit (80%) → Over Budget
- **Bilingual UI** — English and Arabic, including right-to-left layout
- **Currencies** — USD, EGP, and EUR display symbols
- **Light and dark themes**
- **Profile** — display name and gallery photo
- **Contact support** — opens an email draft to the project support address
- **Per-user cloud sync** — Firestore stores each user's transactions, budget, and name; Shared Preferences keeps a local copy

---

## Tech Stack

| Layer | Technology |
| --- | --- |
| UI | Flutter (Material), Sora font |
| Language | Dart SDK `^3.12.2` |
| State management | [flutter_bloc](https://pub.dev/packages/flutter_bloc) (Cubit) |
| Auth | Firebase Authentication (email & password) |
| Cloud data | Cloud Firestore |
| Local data | Shared Preferences |
| Charts | [fl_chart](https://pub.dev/packages/fl_chart) |
| Other | image_picker, url_launcher |

**Architecture:** screens talk to Cubits. `HomeCubit` owns the transaction list and totals. `UserDataRepository` reads and writes local storage and Firestore, then merges both sources so nothing is lost if the cloud is briefly unavailable.

**Supported run targets:** Android, iOS, Web, Windows, and macOS. Linux is not configured for Firebase in this project.

---

## Screens & Modules

```
Splash → Auth Gate → Login / Sign Up
                         ↓ (signed in)
              Bottom navigation + center Add button
         Home · Transactions · Reports · Settings
```

| Screen / module | What it does |
| --- | --- |
| **Splash** | Shows the FLOOSY mark and tagline, then waits a short moment (and restores a web session if needed) before opening the auth gate. |
| **Auth gate** | Listens to Firebase Auth. Logged-out users see Login. Logged-in users load their data and enter the main shell. Logging out clears in-memory wallet data. |
| **Login** | Email and password, live validation, show/hide password, and **Forgot password** (sends a reset email). |
| **Sign up** | Full name, email, and password. Creates a Firebase account and saves the display name. |
| **Home** | Welcome message, balance card (income / expense / net), and the five most recent transactions. |
| **Transactions** | Full history with All / Income / Expense filters and a summary of totals. |
| **Add transaction** | Center floating button. Choose income or expense, amount, title, date, and category, then save. Expenses also increase the budget spent amount. |
| **Reports** | Category breakdown with pie or bar chart, period filters, and sort options. Smaller slices can group into “Other”. |
| **Settings** | Profile name and photo, language, currency, budget limit, dark mode, contact support, and log out. |
| **Data layer** | `TransactionModel`, translations (EN/AR), auth error messages, and `UserDataRepository` (local + Firestore). |

### Expense and income categories

| Expenses | Income |
| --- | --- |
| Food, Transport, Shopping, Bills, Entertainment, Others | Salary, Freelance, Business, Gift, Investment, Other Income |

---

## Project Structure

Only the files that matter for understanding and extending the app:

```
Flosy-Flutter-main/
├── lib/
│   ├── main.dart
│   ├── splash_screen.dart
│   ├── auth_gate.dart
│   ├── app_colors.dart
│   ├── local_storage.dart
│   ├── firebase_options.dart
│   ├── data/
│   │   ├── transaction_model.dart
│   │   ├── user_data_repository.dart
│   │   ├── translations.dart
│   │   └── auth_errors.dart
│   ├── login_page/
│   │   ├── login_screen.dart
│   │   └── cubit/
│   ├── signup_page/
│   │   ├── signup_screen.dart
│   │   └── cubit/
│   ├── home_page/
│   │   ├── home_page.dart
│   │   ├── nav_bar.dart
│   │   ├── balance_card.dart
│   │   ├── transaction_tile.dart
│   │   └── cubit/
│   ├── transactions_page/
│   │   ├── transaction_page.dart
│   │   └── cubit/
│   ├── reports_page/
│   │   ├── reports_screen.dart
│   │   └── cubit/
│   ├── add_transctions/
│   │   ├── add_expense_screen.dart
│   │   ├── expense_category.dart
│   │   └── cubit/
│   ├── settings_page/
│   │   ├── main.dart
│   │   └── cubit/
│   └── assets/fonts/Sora/
├── firestore.rules
├── firebase.json
├── pubspec.yaml
└── README.md
```

Platform folders (`android/`, `ios/`, `web/`, `windows/`, `macos/`) are standard Flutter runners and are omitted here.

### Firestore layout

Access is limited to the signed-in user (`firestore.rules`):

```
users/{userId}
  ├── profileName
  ├── budgetLimit
  ├── budgetSpent
  └── transactions/{transactionId}
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart **3.12.2** or newer  
  Confirm with `flutter doctor`
- A [Firebase](https://console.firebase.google.com/) project with **Authentication** (Email/Password) and **Cloud Firestore** enabled
- For Android/iOS: a device or emulator; for web: Chrome

### 1. Clone and install packages

```bash
git clone https://github.com/<your-username>/Flosy-Flutter.git
cd Flosy-Flutter
flutter pub get
```

### 2. Firebase

This repo already includes FlutterFire config for the training project. To use **your own** Firebase project:

1. Create a project in the Firebase Console.
2. Enable **Email/Password** under Authentication.
3. Create a **Cloud Firestore** database and publish the rules from `firestore.rules`.
4. Register Android / iOS / Web apps as needed.
5. From the project root:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

That regenerates `lib/firebase_options.dart` and platform config files (for example `android/app/google-services.json`).

### 3. Run

```bash
flutter run
```

Pick a device from the list, or target one directly:

```bash
flutter run -d chrome
flutter run -d windows
flutter run -d android
```

### Useful commands

```bash
flutter analyze
flutter test
flutter pub outdated
```

---

## Academic Credit

This project is the **final project** completed for **Robotech Summer Training '26**.

Robotech is a student activity at the **Faculty of Computers and Information Sciences, Ain Shams University**.

The app was built during that training as a complete Flutter product: authentication, local and cloud data, bilingual UI, and the main money-tracking flows described above.

---

## License

This repository is an **educational student project** for Robotech Summer Training '26. It is shared for learning and demonstration. If you reuse the code, keep this academic credit and do not present the work as your own course submission.

---

<p align="center">
  Made with Flutter · FCIS, Ain Shams University · Robotech '26
</p>
