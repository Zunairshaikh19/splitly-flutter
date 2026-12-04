# Splitly 💸

**Split bills with friends, see who owes whom, and settle up in a tap.**

Splitly is a bill splitting app built with Flutter. You make groups (a trip, a shared flat, office lunches), log who paid for what, and the app works out everyone's balance. A debt simplification step cuts the number of payments down, so a group of *n* people never needs more than *n − 1* transfers to get even.

It is a UI-focused portfolio project: data is mock and lives in memory, so it runs anywhere with no backend or setup.

<p align="center">
  <img src="docs/screenshots/home.png" width="230" alt="Home dashboard" />
  <img src="docs/screenshots/group.png" width="230" alt="Group details" />
  <img src="docs/screenshots/add.png" width="230" alt="Add expense" />
</p>

## Features

- **Dashboard** with an animated balance card (you are owed / you owe), quick actions and your groups with per-group balance
- **Groups** with member avatars, total spent, a simplified "who owes whom" list and the full expense history
- **Add expense** with category chips, "paid by" picker and three split modes:
  - **Equally** between any subset of members (leftover paisa handled so shares always add up)
  - **Exact** amounts per person, with live "Rs X left to assign" validation
  - **Percent** per person, converted to exact amounts
- **Settle up** flow: pick a debt, choose an amount and a method (Cash, JazzCash, Easypaisa, bank transfer), confirm, and get an animated success dialog with confetti
- **Friends** tab showing your net balance with each friend across all groups
- **Activity** timeline grouped by day ("Today", "Yesterday", weekday), with "you lent / you borrowed" per item
- **Spending insights**: a donut chart of your share by category, drawn with `CustomPainter` (no chart package)
- **Swipe to delete** an expense, with Undo
- **Expense detail** bottom sheet with the per-person breakdown
- **Create group** with emoji and friend picker
- **Light and dark mode** with a Material 3 theme

## Screenshots

| Home | Group | Add expense |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="240"/> | <img src="docs/screenshots/group.png" width="240"/> | <img src="docs/screenshots/add.png" width="240"/> |
| **Settle up** | **Friends** | **Activity** |
| <img src="docs/screenshots/settle.png" width="240"/> | <img src="docs/screenshots/friends.png" width="240"/> | <img src="docs/screenshots/activity.png" width="240"/> |
| **Expense detail** | **Dark mode** | **New group** |
| <img src="docs/screenshots/detail.png" width="240"/> | <img src="docs/screenshots/dark.png" width="240"/> | <img src="docs/screenshots/create.png" width="240"/> |

## How the balances work

All the money logic lives in [`lib/domain/balance_calculator.dart`](lib/domain/balance_calculator.dart), which is plain Dart with no Flutter imports, so it is easy to test.

1. **Net balance.** For each expense, the payer gets `+amount` and every participant gets `-share`. Settlements move money the other way. The result is one number per person: positive means the group owes them, negative means they owe the group.
2. **Simplify.** Repeatedly match the person who owes the most with the person who is owed the most, and record a payment of the smaller of the two amounts. This clears at least one person per step, so it finishes in at most *n − 1* payments.
3. **Exact paisa.** Equal and percentage splits are calculated in whole paisa, and any leftover paisa goes to the first members, so shares always add up to the bill exactly.

## Project structure

```
lib/
├── core/
│   ├── theme/app_theme.dart        # Material 3 light + dark theme, brand colours
│   └── utils/formatters.dart       # Rs currency and relative date formatting
├── data/
│   ├── models/                     # Person, Group, Expense, Settlement
│   └── mock_data.dart              # Seed data (groups, friends, expenses)
├── domain/
│   ├── balance_calculator.dart     # Net balances, debt simplification, splits
│   └── debt.dart
├── state/
│   └── app_state.dart              # ChangeNotifier: queries + mutations
├── features/
│   ├── home/                       # Shell, dashboard, friends, donut chart
│   ├── group/                      # Group detail, create group
│   ├── expense/                    # Add expense, expense detail sheet
│   ├── settle/                     # Settle up, payment sheet, success dialog
│   └── activity/                   # Activity timeline
└── widgets/                        # Avatars, balance labels, shared UI
```

The app follows a simple layered setup: **models → pure domain logic → `AppState` (Provider) → feature screens**. Swapping the in-memory lists in `AppState` for a database or an API would not touch the UI.

## Tech stack

- Flutter 3.27, Dart 3.6, Material 3
- [`provider`](https://pub.dev/packages/provider) for state management
- [`intl`](https://pub.dev/packages/intl) for currency and date formatting
- Custom animations: `TweenAnimationBuilder` for the balance counter, `CustomPainter` for the donut chart and confetti, `Hero` transitions on group icons, `AnimatedSwitcher` between tabs

## Getting started

```bash
git clone https://github.com/Zunairshaikh19/splitly-flutter.git
cd splitly-flutter
flutter pub get
flutter run
```

Runs on Android, iOS and web.

## Tests

```bash
flutter test
```

Unit tests cover equal and percent splits, net balances, settlements and debt simplification. Widget tests open the app, navigate into a group and add an expense.

## Screenshots tooling

`tool/screenshot_main.dart` is a small entry point that opens any screen directly from a URL parameter (`?screen=group`), used to capture the README screenshots from a web build.

## License

MIT, see [LICENSE](LICENSE).

---

Made by **Zunair Shaikh** as part of a Flutter portfolio.
