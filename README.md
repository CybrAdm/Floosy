<p align="center">
  <img src="assets/icon/app_icon.png" width="110" alt="Floosy app icon" />
</p>

<h1 align="center">Floosy</h1>

<p align="center">A personal finance app for tracking income, expenses, and monthly budgets, in English and Arabic.</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Firebase-DD2C00?style=flat-square&logo=firebase&logoColor=white" alt="Firebase" />
  <img src="https://img.shields.io/badge/State-Cubit-13B9FD?style=flat-square" alt="State management: Cubit" />
</p>

## Features

**Track money**
- Add, edit, and delete income and expenses, with undo
- Six expense categories and six income categories
- Search transactions and filter them by type, category, or date

**Stay on budget**
- Set a budget limit and follow progress from the home screen
- Get a warning at 80% of the limit, and another when you reach or pass it

**See where it goes**
- Switch between pie and bar charts
- View all time, this month, or this week
- Sort category details by newest activity or by amount

**Make it yours**
- English and Arabic, with full right-to-left layout
- Light and dark themes
- EGP, USD, and EUR

**Account and security**
- Email and password sign-in with Firebase Authentication, including password reset
- Biometric unlock on supported Android and iOS devices
- Change your password, or delete your account with its data

## How it works

| Layer | Approach |
|---|---|
| State management | `flutter_bloc`, with a Cubit for each feature |
| Cloud data | Cloud Firestore, stored per user under `users/{uid}` |
| Local data | `shared_preferences` cache, merged with cloud data by transaction ID |
| Access control | [Firestore rules](firestore.rules) let users read and write only their own documents |
| Charts | `fl_chart` |
| Biometrics | `local_auth` |

## Getting started

**You need:** the [Flutter SDK](https://docs.flutter.dev/get-started/install) with Dart 3.12 or later.

```bash
git clone https://github.com/CybrAdm/Floosy.git
cd Floosy
flutter pub get
flutter run
```

To use your own Firebase project, enable Email/Password sign-in and Cloud Firestore, then run:

```bash
flutterfire configure
firebase deploy --only firestore:rules
```

## Project structure

```
lib/
├── main.dart               # Firebase setup, themes, and global Cubits
├── auth_gate.dart          # routes between login and app, handles biometric unlock
├── login_page/  signup_page/
├── home_page/              # balance card, budget progress, navigation bar
├── add_transctions/        # transaction form and categories
├── transactions_page/      # search and filters
├── reports_page/           # charts and category details
├── settings_page/          # profile, language, currency, theme, budget, account
└── data/                   # models, translations, Firestore repository
```

Each feature folder keeps its Cubit and state in its own `cubit/` folder.

## Credits

Team project from a university summer training program. This repository is maintained by **Adam Ahmed Abdelbaset** · [GitHub](https://github.com/CybrAdm) · [LinkedIn](https://linkedin.com/in/adamahmed6)
