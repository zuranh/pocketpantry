# PocketPantry

GIN528 – Mobile Programming · Final Exam Part 1 (take-home) · Fall 2026/2027

**Name:** Carlos Bounahed Harb
**Student ID:** 202401891

**Demo video:** <Drive  [https://drive.google.com/file/d/1aIcpkFErCM4q9R9QKqV-HbCoJVCWHpsS/view?usp=drive_link](https://drive.google.com/file/d/12Xxyc0srgmSQ6quUfQGRpzpjHbkLPv_5/view?usp=drive_link) >

**APK:** <Drive [https://drive.google.com/file/d/1aIcpkFErCM4q9R9QKqV-HbCoJVCWHpsS/view?usp=drive_link](https://drive.google.com/file/d/1aIcpkFErCM4q9R9QKqV-HbCoJVCWHpsS/view?usp=drive_link) >

PocketPantry records the food you have at home and shows what expires soon, so you use it in time.

## My three rules (from student ID 202401891)

| Rule                  | How I got it                                                                      | Value                                                                              |
| --------------------- | --------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| **A. Soon threshold** | Last digit of the ID is **1** → table (1 or 6 → 3 days)                           | **3 days**                                                                         |
| **B. Sort order**     | Second-to-last digit is **9**, which is odd → by name                             | **By name**: A–Z; items with the same name → fewest days left first                |
| **C. Extra field**    | Sum of the digits: 2+0+2+4+0+1+8+9+1 = **27**; 27 ÷ 3 = 9 remainder **0** → Price | **Price**: a number ≥ 0, shown with two decimals and the currency, e.g. `3.50 USD` |

Status rule: `daysLeft = expiry date − today` in calendar days.
`daysLeft < 0` → **Expired** (red), `0 … 3` → **Soon** (orange), `> 3` → **OK** (green).

The rules are in one file, [`lib/logic/rules.dart`](lib/logic/rules.dart) (`soonThreshold = 3`, `sortItems`, `formatPrice`, …), and the app and the tests use them from there.

## Framework: Flutter

I chose Flutter because:

- one Dart codebase runs on Android and iOS, and it builds an APK directly;
- the form tools are built in (`Form`, `TextFormField` validators, `showDatePicker`), and they cover the add/edit screen;
- `flutter_test` runs unit tests and widget tests without a phone;
- the packages I need are official and simple: `shared_preferences` for saving and `http` for the web service.

## Features

| #   | Feature                                                                                                                                                         | Where                                            |
| --- | --------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------ |
| 1   | Status rule (threshold 3 days)                                                                                                                                  | `lib/logic/rules.dart` → `daysLeft`, `statusFor` |
| 2   | List screen: name, colored status, days text, price, sorted by name, `PocketPantry (n)` title, empty message, Add button                                        | `lib/screens/list_screen.dart`                   |
| 3   | Add / Edit form: name required (≤ 40 chars), expiry date picker (not in the past when adding), price ≥ 0 with ≤ 2 decimals, an error next to each invalid field | `lib/screens/edit_screen.dart`                   |
| 4   | Barcode lookup on Open Food Facts: progress indicator and disabled button while waiting, `Product not found`, `No connection, try again`                        | `lib/services/barcode_service.dart`              |
| 5   | Detail screen with Edit and Delete; the `Delete <name>?` dialog has Cancel / Delete                                                                             | `lib/screens/detail_screen.dart`                 |
| 6   | Persistence with `shared_preferences` (JSON)                                                                                                                    | `lib/data/pantry_repository.dart`                |
| 7   | Automated tests                                                                                                                                                 | `test/`                                          |

Test barcode: `3017624010701` (Nutella).

## How to run the app

### Option 1: install the APK on an Android phone (nothing to install on the computer)

1. Download the APK from the link in my submission. It is also on GitHub: **Actions** tab → latest green run → **Artifacts** → `pocketpantry-apk`, which contains `app-release.apk`.
2. Open it on the phone and allow "Install unknown apps" when asked.

### Option 2: run from the source code

Requirements: [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable), Android Studio with an emulator or a phone with USB debugging.

```bash
git clone https://github.com/zuranh/pocketpantry.git
cd pocketpantry
flutter create . --platforms=android --project-name pocketpantry --org lb.edu.usek   # only the first time: generates the android/ folder
flutter pub get
flutter run
```

To build the APK yourself: `flutter build apk --release` (output: `build/app/outputs/flutter-apk/app-release.apk`).
For the barcode lookup in a release build, `android/app/src/main/AndroidManifest.xml` must contain
`<uses-permission android:name="android.permission.INTERNET"/>`. The GitHub workflow adds it automatically.

## How to run the tests

```bash
flutter test
```

The tests also run on GitHub at every push (see the **Actions** tab, workflow `.github/workflows/build.yml`).

| File                             | What it checks                                                                                                                                                                                                                                                |
| -------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `test/rules_test.dart`           | Status rule at **−1, 0, 3 (threshold) and 4 (threshold + 1)**; daysLeft ignores the time of day; days text; **sort by name with the tie-break** (same name → fewest days left first, case-insensitive); price format and validation; name and date validation |
| `test/barcode_service_test.dart` | Lookup found / status 0 / no name / no internet / server error (with a fake HTTP client, no real network)                                                                                                                                                     |
| `test/widget_test.dart`          | Empty list, sorted list with the three statuses, form errors on an empty Save, barcode fills the name, delete dialog (Cancel keeps, Delete removes and saves)                                                                                                 |

## Screenshots

| List                               | Add / Edit (with errors)           | Barcode lookup                         | Detail                                 | Delete dialog                          |
| ---------------------------------- | ---------------------------------- | -------------------------------------- | -------------------------------------- | -------------------------------------- |
| ![List](docs/screenshots/list.png) | ![Form](docs/screenshots/form.png) | ![Lookup](docs/screenshots/lookup.png) | ![Detail](docs/screenshots/detail.png) | ![Delete](docs/screenshots/delete.png) |

## Project structure

```
lib/
  main.dart                     app start, theme
  models/pantry_item.dart       the item (name, expiry, price, barcode) + JSON
  logic/rules.dart              my rules: status, days text, sort, price, validation
  data/pantry_repository.dart   load / add / update / delete + save (shared_preferences)
  services/barcode_service.dart Open Food Facts lookup
  screens/                      list, add/edit, detail
  widgets/status_chip.dart      colored Expired / Soon / OK label
test/                           unit and widget tests
```

## One thing I would improve

Add **expiry notifications**: a local notification in the morning when an item becomes "Soon" (3 days left). The user would then not have to open the app to see what to use first. I would also add a camera barcode scanner so the user does not have to type the barcode.
