# JB SPALAH (`app-spa-jb`)

Built by **OK Lah App Studio** (`com.oklahappstudio.jbspalah`). A Flutter Android app for Malaysians and Singaporeans discovering massage studios, onsens, reflexology lounges, and wellness sanctuaries across **Johor Bahru, Malaysia**.

## Features

- **Explore Directory**: Browse Johor Bahru spas with live search, area chips (`Mount Austin`, `JB City Centre`, `Southkey & Pelangi`, `Bukit Indah`, `Skudai & Sutera`, `Eco Botanic`, `Taman Molek`), treatment style filters, an **Open Now** toggle, and sorting (`Top Rated`, `Lowest Price`, `Most Reviewed`, `Name A–Z`).
- **Causeway & Tuas Status**: Check live **Woodlands Causeway** and **Tuas Second Link** Singapore LTA checkpoint traffic camera snapshots (keyless via `data.gov.sg`) alongside matching JB spa district shortcuts before crossing.
- **Google Places & Custom Photos**:
  - Pass `--dart-define=GOOGLE_PLACES_API_KEY=...` to load live Johor Bahru spa data and official Google Place photos (with author attribution and automatic local fallback).
  - Bundle local custom spa photos in `assets/images/` via `"assetImage"` / `"assetImages"` in `assets/data/jb_spas.json`.
  - Add or edit your own custom spa photo directly in the app from your device gallery (`image_picker`) or an HTTPS image URL.
- **Interactive Johor Bahru Map**: Built with `flutter_map` + OpenStreetMap (no API key required to start), featuring district quick-jump pills, price pins, zoom/recenter controls, and a synchronized swipeable preview carousel.
- **Saved Favorites**: Shortlist spas persistently on-device using `shared_preferences`, with undoable removal.
- **Spa Details & MYR/SGD Visit Estimator**: Full JB address, recommended Causeway vs Tuas crossing pill, hours, quick action links (`Directions`, `Call`, `WhatsApp`, `On Map`), facility tags, unified custom + Google photo gallery, and an interactive treatment menu estimator in `RM` with indicative `~SGD`.

## Project Structure

```text
├── .github/
│   ├── ISSUE_TEMPLATE/         # Bug report & feature/listing templates
│   ├── workflows/flutter_ci.yml# Format, analyze, test, and debug APK CI
│   └── pull_request_template.md
├── android/
│   ├── app/build.gradle.kts    # Package ID com.oklahappstudio.jbspalah & optional release signing
│   └── key.properties.example  # Template for release keystore configuration
├── assets/
│   ├── data/jb_spas.json       # Starter Johor Bahru spa sample dataset
│   └── images/                 # Bundled custom spa photos (.jpg/.png/.webp)
├── lib/
│   ├── app.dart                # Root MaterialApp and 4-tab NavigationBar shell
│   ├── main.dart               # App initialization
│   ├── models/                 # Spa & CheckpointCamera/CrossingSnapshot models
│   ├── repositories/           # Local, GooglePlaces & LtaCrossing repositories
│   ├── screens/                # Explore, Map, Crossing, Saved, and SpaDetail screens
│   ├── state/                  # SpaDirectoryController & CrossingStatusController
│   ├── theme/                  # Material 3 botanical wellness theme & colors
│   ├── utils/                  # ExternalMaps / Phone / WhatsApp launcher helpers
│   └── widgets/                # SpaArtworkBanner & SpaCard
└── test/widget_test.dart       # Unit and widget tests
```

## Getting Started

```bash
flutter pub get
# Run with bundled offline sample data
flutter run

# Or run with live Google Places API (New) listings & photos
flutter run --dart-define=GOOGLE_PLACES_API_KEY=YOUR_KEY
```

### Google Places API Key Setup & Security

1. In Google Cloud Console, enable **Places API (New)** on your project.
2. Create an API key restricted to **Places API (New)** and restricted to your **Android app** (package name `com.oklahappstudio.jbspalah` plus your debug/release SHA-1 certificate fingerprint).
3. Never commit API keys to Git or paste them into source files. Always supply the key at build/run time via `--dart-define=GOOGLE_PLACES_API_KEY=...` (or `--dart-define-from-file` with an ignored local JSON file):
   ```bash
   flutter build apk --release --dart-define=GOOGLE_PLACES_API_KEY=YOUR_KEY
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

1. **Configure Google Places API Key or Custom Photos**: Pass `--dart-define=GOOGLE_PLACES_API_KEY=...` for live Google listings/photos, or place custom photos under `assets/images/` and reference them in `assets/data/jb_spas.json`.
2. **Add Brand App Icon & Splash**: Use `flutter_launcher_icons` and `flutter_native_splash` with your **OK Lah App Studio** & **JB SPALAH** artwork.
3. **Add Live Backend (Optional)**: Connect Firebase Firestore / REST API for verified treatment menus, promotions, and user accounts.
