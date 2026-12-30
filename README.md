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
- **Spa Details & Live MYR ⇄ SGD Visit Estimator**: Full JB address, recommended Causeway vs Tuas crossing pill, hours, quick action links (`Directions`, `Call`, `WhatsApp` or `Website`, `On Map`), facility tags, unified custom + Google photo gallery, live bidirectional **MYR ↔ SGD & SGD ↔ MYR** exchange-rate converter (`Frankfurter` + `Open ExchangeRate-API` with cached offline fallback), and an interactive treatment menu estimator.
- **Privacy & Play Store Readiness**: In-app Privacy & Data Info sheet, [docs/privacy-policy.html](docs/privacy-policy.html), verified JB spa venues, no cleartext HTTP traffic, and Play Store checklist at [docs/PLAY_STORE_CHECKLIST.md](docs/PLAY_STORE_CHECKLIST.md).

## Project Structure

```text
├── .agents/
│   └── environment.json        # Cloud workspace auto-install configuration
├── .github/
│   ├── ISSUE_TEMPLATE/         # Bug report & feature/listing templates
│   ├── workflows/flutter_ci.yml# JB SPALAH CI/CD (checks, APK, Play Store AAB, tag releases)
│   └── pull_request_template.md
├── .vscode/
│   └── launch.json             # IDE launch profiles (offline, dart_defines, Chrome web)
├── android/
│   ├── app/build.gradle.kts    # Package ID com.oklahappstudio.jbspalah & optional release signing
│   └── key.properties.example  # Template for release keystore configuration
├── assets/
│   ├── data/jb_spas.json       # Verified Johor Bahru spa dataset across 7 districts
│   └── images/                 # Bundled custom spa photos (.jpg/.png/.webp)
├── config/
│   └── dart_defines.example.json # Local template for GOOGLE_PLACES_API_KEY
├── docs/
│   ├── DESIGN.md               # Design system & UX guidelines
│   ├── ONBOARDING.md           # New developer quick-start, architecture & release guide
│   ├── PLAY_STORE_CHECKLIST.md # Play Console readiness & signing guide
│   └── privacy-policy.html     # Public Privacy Policy HTML for Google Play
├── scripts/
│   ├── setup.sh                # Idempotent toolchain & dependency setup script
│   ├── start_app.sh            # One-command macOS / Linux app launcher
│   └── start_app.ps1           # One-command Windows PowerShell app launcher
├── lib/
│   ├── app.dart                # Root MaterialApp and 4-tab NavigationBar shell
│   ├── main.dart               # App initialization
│   ├── models/                 # Spa, CheckpointCamera & ExchangeRate models
│   ├── repositories/           # Local, GooglePlaces, LtaCrossing & LiveExchangeRate repos
│   ├── screens/                # Explore, Map, Crossing, Saved, and SpaDetail screens
│   ├── state/                  # SpaDirectory, CrossingStatus & ExchangeRate controllers
│   ├── theme/                  # Joyful sunlit tropical Material 3 theme & colors
│   ├── utils/                  # ExternalMaps / Phone / WhatsApp / Website helpers
│   └── widgets/                # SpaArtworkBanner, SpaCard, ExchangeRateConverterCard & AppInfoSheet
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
- Open the cloned `app-spa-jb` folder and press **F5** using the **JB SPALAH (Local Curated Data)** or **JB SPALAH (With config/dart_defines.json)** launch profile in `.vscode/launch.json`.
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
3. Never commit API keys to Git. Put your key inside the git-ignored `config/dart_defines.json` locally (or pass `--dart-define=GOOGLE_PLACES_API_KEY=...`), and add a **`GOOGLE_PLACES_API_KEY`** repository secret on GitHub Actions if you want CI-built APKs/AABs to include Google Places photos automatically:
   ```bash
   flutter build apk --release --dart-define=GOOGLE_PLACES_API_KEY=YOUR_KEY
   ```

### Quality Checks & CI/CD Pipeline

```bash
dart format lib test
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```

`.github/workflows/flutter_ci.yml` runs on pushes/PRs to `main`, `v*` version tags, and manual **Run workflow** triggers:
- Checks formatting, `flutter analyze`, and `flutter test -r expanded`.
- Builds and uploads downloadable Android artifacts: `jb-spalah-debug-apk`, `jb-spalah-release-apk` (`app-release.apk`), and `jb-spalah-release-aab` (`app-release.aab`).
- Supports optional Play Store release signing via GitHub Actions Secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`).
- Pushing a version tag (e.g. `git tag v0.2.0 && git push origin v0.2.0`) automatically publishes a GitHub Release with `JB-SPALAH-v0.2.0.apk` and `JB-SPALAH-v0.2.0.aab`.

## Release Signing (When Ready for Play Store)

1. Generate an Android upload keystore (`keytool`).
2. Copy `android/key.properties.example` to `android/key.properties` and fill in your keystore path and passwords (`android/key.properties` and `*.jks` are git-ignored), or set the GitHub Secrets listed above.
3. Build a signed release App Bundle:
   ```bash
   flutter build appbundle --release
   ```

## Suggested Next Steps

1. **Add Play Store Signing & Phone Screenshots**: Configure your upload keystore (`android/key.properties` or GitHub Secrets) and capture 2–4 phone screenshots alongside [`docs/play-store/`](docs/play-store/) graphics.
2. **Host Privacy Policy & Start Closed Testing**: Publish `docs/privacy-policy.html` (e.g. via GitHub Pages) and upload your signed `.aab` to Google Play **Closed testing** for 12+ testers over 14 consecutive days (for new personal Play Console accounts).
3. **Configure Google Places API Key (Optional)**: Pass `--dart-define=GOOGLE_PLACES_API_KEY=...` (or add GitHub secret `GOOGLE_PLACES_API_KEY`) for live Google photos & hours across JB.

## BMAD Workflow

This repo uses BMad Method v7. Skills live in `.agents/skills/` (agents: `bmad`, `bmad-agent-dev`, `bmad-agent-po`, ...), config in `_bmad/`, planning output in `_bmad-output/<epic>/`. Context: `AGENTS.md`, `docs/DESIGN.md`. Track work with `python3 _bmad/method/scripts/tickets.py status|trace <epic>`.
