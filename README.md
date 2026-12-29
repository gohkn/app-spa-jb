# JB Spa Guide (`app-spa-jb`)

A Flutter Android app for discovering massage studios, onsens, reflexology lounges, and wellness sanctuaries across **Johor Bahru, Malaysia**.

## Features

- **Explore Directory**: Browse Johor Bahru spas with live search, area chips (`Mount Austin`, `JB City Centre`, `Southkey & Pelangi`, `Bukit Indah`, `Skudai & Sutera`, `Eco Botanic`, `Taman Molek`), treatment style filters, an **Open Now** toggle, and sorting (`Top Rated`, `Lowest Price`, `Most Reviewed`, `Name A–Z`).
- **Interactive Johor Bahru Map**: Built with `flutter_map` + OpenStreetMap (no API key required to start), featuring district quick-jump pills, price pins, zoom/recenter controls, and a synchronized swipeable preview carousel.
- **Saved Favorites**: Shortlist spas persistently on-device using `shared_preferences`, with undoable removal.
- **Spa Details & MYR Visit Estimator**: Full JB address, hours, quick action links (`Directions`, `Call`, `WhatsApp`, `On Map`), facility tags, and an interactive treatment menu estimator in Malaysian Ringgit (`RM`).

## Project Structure

```text
├── .github/
│   ├── ISSUE_TEMPLATE/         # Bug report & feature/listing templates
│   ├── workflows/flutter_ci.yml# Format, analyze, test, and debug APK CI
│   └── pull_request_template.md
├── android/
│   ├── app/build.gradle.kts    # Supports optional key.properties release signing
│   └── key.properties.example  # Template for release keystore configuration
├── assets/data/jb_spas.json    # Starter Johor Bahru spa sample dataset
├── lib/
│   ├── app.dart                # Root MaterialApp and 3-tab NavigationBar shell
│   ├── main.dart               # App initialization
│   ├── models/spa.dart         # Spa & SpaServiceItem models + schedule logic
│   ├── repositories/           # SpaRepository interface + LocalSpaRepository
│   ├── screens/                # Explore, Map, Saved, and SpaDetail screens
│   ├── state/                  # SpaDirectoryController (ChangeNotifier)
│   ├── theme/                  # Material 3 botanical wellness theme & colors
│   ├── utils/                  # ExternalMaps / Phone / WhatsApp launcher helpers
│   └── widgets/                # SpaArtworkBanner & SpaCard
└── test/widget_test.dart       # Unit and widget tests
```

## Getting Started

```bash
flutter pub get
flutter run
```

### Quality Checks & Build

```bash
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```

On pushes and pull requests to `main`, `.github/workflows/flutter_ci.yml` automatically runs formatting checks, `flutter analyze`, `flutter test`, and uploads a downloadable `jb-spa-guide-debug-apk` artifact on GitHub Actions.

## Release Signing (When Ready for Play Store)

1. Generate an Android upload keystore (`keytool`).
2. Copy `android/key.properties.example` to `android/key.properties` and fill in your keystore path and passwords (`android/key.properties` and `*.jks` are git-ignored).
3. Build a release App Bundle:
   ```bash
   flutter build appbundle --release
   ```

## Suggested Next Steps

1. **Replace Sample Data**: Update `assets/data/jb_spas.json` with verified Johor Bahru spa details, phone/WhatsApp numbers, and real photos, or implement a backend/API class conforming to `SpaRepository`.
2. **Add Brand App Icon & Splash**: Use `flutter_launcher_icons` and `flutter_native_splash` once you finalize your logo.
3. **Add Live Backend (Optional)**: Connect Firebase Firestore / REST API for live reviews, promotions, and user accounts.
