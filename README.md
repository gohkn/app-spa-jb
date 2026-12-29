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
├── .agents/
│   └── environment.json        # Cloud workspace auto-install configuration
├── .github/
│   ├── ISSUE_TEMPLATE/         # Bug report & feature/listing templates
│   ├── workflows/flutter_ci.yml# JB SPALAH CI/CD (checks, debug/release APKs, tag releases)
│   └── pull_request_template.md
├── .vscode/
│   └── launch.json             # IDE launch profiles (offline, dart_defines, Chrome web)
├── android/
│   ├── app/build.gradle.kts    # Package ID com.oklahappstudio.jbspalah & optional release signing
│   └── key.properties.example  # Template for release keystore configuration
├── assets/
│   ├── data/jb_spas.json       # Starter Johor Bahru spa sample dataset
│   └── images/                 # Bundled custom spa photos (.jpg/.png/.webp)
├── config/
│   └── dart_defines.example.json # Local template for GOOGLE_PLACES_API_KEY
├── scripts/
│   ├── setup.sh                # Idempotent toolchain & dependency setup script
│   ├── start_app.sh            # One-command macOS / Linux app launcher
│   └── start_app.ps1           # One-command Windows PowerShell app launcher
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

## Getting Started (One-Command Setup & Launch)

### macOS / Linux
```bash
bash scripts/setup.sh        # Checks Flutter SDK, installs packages, creates config/dart_defines.json
bash scripts/start_app.sh    # Launches JB SPALAH (pass -d chrome for web)
```

### Windows (PowerShell)
```powershell
.\scripts\start_app.ps1      # Installs packages, creates config/dart_defines.json, launches app
```

### VS Code / Cursor / Android Studio
- Open the cloned `app-spa-jb` folder and press **F5** using the **JB SPALAH (Local Sample Data)** or **JB SPALAH (With config/dart_defines.json)** launch profile in `.vscode/launch.json`.
- Or run directly with:
  ```bash
  flutter pub get
  flutter run
  # Or with live Google Places API (New) listings & photos:
  flutter run --dart-define=GOOGLE_PLACES_API_KEY=YOUR_KEY
  ```

### Google Places API Key Setup & Security

1. In Google Cloud Console, enable **Places API (New)** on your project.
2. Create an API key restricted to **Places API (New)** and restricted to your **Android app** (package name `com.oklahappstudio.jbspalah` plus your debug/release SHA-1 certificate fingerprint).
3. Never commit API keys to Git. Put your key inside the git-ignored `config/dart_defines.json` locally (or pass `--dart-define=GOOGLE_PLACES_API_KEY=...`), and add a **`GOOGLE_PLACES_API_KEY`** repository secret on GitHub Actions if you want CI-built APKs to include Google Places photos automatically:
   ```bash
   flutter build apk --release --dart-define=GOOGLE_PLACES_API_KEY=YOUR_KEY
   ```

### Quality Checks & CI/CD Pipeline

```bash
dart format lib test
flutter analyze
flutter test
flutter build apk --release
```

`.github/workflows/flutter_ci.yml` runs on pushes/PRs to `main`, `v*` version tags, and manual **Run workflow** triggers:
- Checks formatting, `flutter analyze`, and `flutter test -r expanded`.
- Builds and uploads downloadable Android APKs: `jb-spalah-debug-apk` and (on `main`/tags/manual runs) `jb-spalah-release-apk` (`app-release.apk`).
- Pushing a version tag (e.g. `git tag v0.1.0 && git push origin v0.1.0`) automatically publishes a GitHub Release with `JB-SPALAH-v0.1.0.apk` attached.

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
