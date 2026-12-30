# Developer Onboarding Guide — JB SPALAH (`app-spa-jb`)

Welcome to **JB SPALAH** (`com.oklahappstudio.jbspalah`), a Flutter Android app by **OK Lah App Studio** for discovering spas, reflexology lounges, and onsens in **Johor Bahru, Malaysia**, complete with live Causeway & Tuas checkpoint cameras, MYR ⇄ SGD currency conversion, and cross-border trip planning.

This guide gives any new developer everything needed to set up, understand, test, and ship the app without external hand-holding.

---

## 1. 5-Minute Local Setup

### Prerequisites
- **Flutter SDK** (Dart `^3.14.0` / Flutter 3.x)
- **Java 21** + **Android SDK** (for Android emulator/device builds)
- **Python 3 + `uv`** (optional, only needed for BMAD `tickets.py` tracking)

### One-Command Setup & Run
**macOS / Linux:**
```bash
git clone https://github.com/gohkn/app-spa-jb.git
cd app-spa-jb
bash scripts/setup.sh
bash scripts/start_app.sh          # or pass -d chrome for web preview
```

**Windows (PowerShell):**
```powershell
git clone https://github.com/gohkn/app-spa-jb.git
cd app-spa-jb
.\scripts\start_app.ps1
```

**Manual Run:**
```bash
flutter pub get
flutter run
# Optional: enable live Google Places API (New) listings & photos
flutter run --dart-define=GOOGLE_PLACES_API_KEY=YOUR_KEY
```

> [!IMPORTANT]
> Never commit `config/dart_defines.json`, `android/key.properties`, or any `*.jks` keystore file. All three are git-ignored.

---

## 2. Architecture & Code Map

The app uses a **4-tab Material 3 shell** (`lib/app.dart`) backed by `ChangeNotifier` controllers and `SharedPreferences` for 100% on-device persistence (no user accounts or backend servers).

```text
lib/
├── main.dart                          # App entry point, AdMob init, SharedPreferences setup
├── app.dart                           # Root MaterialApp + 4-tab NavigationBar (Explore, Map, Crossing, Saved)
├── data/
│   └── sg_jb_holidays.dart            # Offline 2026–2027 SG & Johor public holiday jam calendar
├── models/
│   ├── spa.dart                       # Spa & SpaServiceItem models, hours, distances, filters
│   ├── crossing_status.dart           # CheckpointSide (causeway/tuas), CheckpointCamera, snapshot
│   └── exchange_rate.dart             # ExchangeRateSnapshot (MYR ⇄ SGD conversion helpers)
├── repositories/
│   ├── spa_repository.dart            # LocalSpaRepository loading assets/data/jb_spas.json
│   ├── google_places_spa_repository.dart # Optional Places API (New) enrichment + fallback
│   ├── crossing_repository.dart       # Keyless LTA traffic camera feed (data.gov.sg)
│   └── exchange_rate_repository.dart  # Frankfurter + Open ER-API live FX feeds with cache
├── state/
│   ├── spa_directory_controller.dart  # Search, filters, favorites, notes, visited, ratings, recently viewed
│   ├── crossing_status_controller.dart# Selected crossing side, pinned cam, border checklist
│   └── exchange_rate_controller.dart  # Live/cached MYR ⇄ SGD rate state
├── screens/
│   ├── explore_screen.dart            # Directory, filters, spotlight, recently viewed, AdBanner, Welcome sheet
│   ├── map_screen.dart                # flutter_map + OpenStreetMap + CIQ/RTS/Tuas pins + carousel
│   ├── crossing_screen.dart           # Live cams + zoom viewer, FX card, holidays, payment guide, RTS preview
│   ├── favorites_screen.dart          # Saved shortlist, budget summary, Compare toggle, WhatsApp share
│   └── spa_detail_screen.dart         # Full details, 1–4 pax estimator, per-pax split, visit log, counter card
├── services/
│   └── spa_admob_service.dart         # Safe AdMob initialization (test/live unit IDs)
├── theme/
│   └── app_theme.dart                 # Tropical Emerald & Linen Material 3 theme (AppColors)
├── utils/
│   ├── external_links.dart            # Safe HTTPS / tel: / WhatsApp / Google Calendar launchers
│   └── shortlist.dart                 # Shortlist sorting, budget range & share-text helpers
└── widgets/
    ├── app_info_sheet.dart            # Privacy & Data Info, Share App, Report/Suggest
    ├── exchange_rate_card.dart        # Interactive MYR ⇄ SGD converter sheet
    ├── spa_ad_banner.dart             # Live AdMob banner (collapses in kReleaseMode if unloaded)
    ├── spa_artwork_banner.dart        # Card/hero image + category & area pills
    └── spa_card.dart                  # Directory card with 44dp favorite button & Visited badge
```

---

## 3. Non-Negotiable Engineering Rules

1. **Privacy First (`INV-1`)**: All user data (favorites, private notes, visited stamps, 1–5★ personal ratings, recently viewed spas, border checklist, default crossing side, welcome prompt flag) stays on-device in `SharedPreferences`. No custom tracking servers or PII collection.
2. **Safe Links (`INV-2`)**: Only `https://` and `tel:` URLs are permitted via `ExternalLinks`. No cleartext `http://` traffic (`usesCleartextTraffic="false"`).
3. **Narrow Viewport Resilience**: Every new UI must render with **zero `RenderFlex` overflows** at **`340px` width and `1.25x` text scale**. Prefer `Wrap`, `Flexible`, and `Expanded` over rigid `Row`s.
4. **44dp Touch Targets**: All interactive buttons/icons must meet at least `44×44dp` (`BoxConstraints(minWidth: 44, minHeight: 44)` or `Size(44, 44)`).
5. **AdMob & R8 Safety**:
   - `SpaAdBanner` collapses (`SizedBox.shrink()`) in `kReleaseMode` if no live ad is loaded so the dummy preview never ships to production.
   - `android/app/proguard-rules.pro` keeps `androidx.work.impl.WorkDatabase_Impl` and `RoomDatabase` subclasses to prevent AdMob release-build startup crashes.

---

## 4. Running Checks & Writing Tests

Always run these three commands before committing:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

### Widget Test Tips (see `test/widget_test.dart`)
- Reuse `loadedAssetSpas` loaded once in `setUpAll()` — never call `rootBundle.loadString` inside `testWidgets` (slows tests significantly).
- Add new tests inside `main()`'s `group(...)` blocks (helper fake classes sit below `main()`).
- Always include a `340x820` @ `TextScaler.linear(1.25)` check with `expect(tester.takeException(), isNull)` for new screens/sheets.

---

## 5. BMAD Feature Workflow

This project tracks feature rounds in `_bmad-output/`:
- **`_bmad-output/ROUNDS.md`**: History of Rounds 1–11, test counts, release tags, and lessons learned.
- **`_bmad-output/epic-round*/`**: Epic spec (`.md`) and story tickets (`tickets/tickets.toml`).
- Verify ticket traceability with:
  ```bash
  uv run _bmad/method/scripts/tickets.py --project-root . trace <epic-folder-name>
  ```

---

## 6. Releasing & CI/CD

GitHub Actions (`.github/workflows/flutter_ci.yml`) runs formatting, `flutter analyze`, `flutter test`, and Android APK + AAB builds on every push to `main` and every `v*` tag.

To cut a new release:
1. Bump `version:` in `pubspec.yaml` (e.g. `1.10.0+15` -> `1.11.0+16`).
2. Add release notes to `CHANGELOG.md` and update `_bmad-output/ROUNDS.md`.
3. Commit, push `main`, and push an annotated tag:
   ```bash
   git tag -a v0.12.0 -m "v0.12.0 <summary>"
   git push origin v0.12.0
   ```
4. Watch the build and verify `app-release.apk` and `app-release.aab` on the GitHub Release:
   ```bash
   gh run watch --exit-status
   gh release view v0.12.0 -R gohkn/app-spa-jb
   ```

For Play Store submission steps (AdMob IDs, `docs/app-ads.txt`, Data Safety, Closed Testing), see [`docs/PLAY_STORE_CHECKLIST.md`](PLAY_STORE_CHECKLIST.md).
