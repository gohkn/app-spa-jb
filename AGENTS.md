<!-- Verified 2026-12-31 against v0.11.0. -->

# jb_spa_finder (JB SPALAH)

Flutter Android (and web demo) app for discovering Johor Bahru spas, onsens, and reflexology lounges with live Woodlands/Tuas border camera feeds, OpenStreetMap directions, and live MYR ↔ SGD conversion (`com.oklahappstudio.jbspalah` by **OK Lah App Studio**). BMAD planning specs and vertical tickets live in `_bmad-output/`.

## Policy

- Never commit `config/dart_defines.json`, `android/key.properties`, or `*.jks` signing keys; keep API keys in `--dart-define` or GitHub Secrets (`GOOGLE_PLACES_API_KEY`, `ANDROID_KEYSTORE_*`).
- Allow HTTPS endpoints and `tel:` links only (`android:usesCleartextTraffic="false"`, `android:allowBackup="false"` in `android/app/src/main/AndroidManifest.xml`); sanitize user-supplied image URLs and asset paths via `Spa.sanitizeHttpsUrl` and `Spa.sanitizeAssetImagePath`.
- Preserve existing non-invasive Photo Picker behavior (`image_picker`); never add broad `READ_MEDIA_IMAGES`, location tracking, or third-party analytics/PII tracking (`google_mobile_ads` is release-gated via `SpaAdBanner` and documented in `docs/app-ads.txt`).

## Where things are

- New developer quick-start & architecture guide: `docs/ONBOARDING.md`.
- Contributing checklist & venue JSON schema: `CONTRIBUTING.md`.
- Visual tokens, contrast rules, and component layout contracts: `docs/DESIGN.md` (implemented in `lib/theme/app_theme.dart`).
- Google Play release signing & compliance checklist: `docs/PLAY_STORE_CHECKLIST.md`.
- CI checks, APK/AAB builds, and tag release pipeline: `.github/workflows/flutter_ci.yml`.
- BMAD v7 workflows, templates & ticket tree: `_bmad/config.toml`, `_bmad-output/_templates/`, and `_bmad-output/`.
- App architecture layers under `lib/`: `data/`, `models/`, `repositories/`, `services/`, `state/`, `screens/`, `widgets/`, `utils/`.

## Running and verifying

- Run full verification locally before committing: `bash scripts/setup.sh --verify` (runs `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test`).
- Build release artifacts: `flutter build appbundle --release` and `flutter build apk --release` (JDK 21 required by Gradle).
- Check BMAD ticket integrity across all epics: `bash scripts/bmad_check.sh` (or `uv run _bmad/method/scripts/tickets.py --project-root . trace <epic-folder>`).
- Run app locally with `bash scripts/start_app.sh` (or `-d chrome` for web).

## Conventions that differ from defaults

- UI displays Singapore dollars as `S$` (`formatSgdFromMyr`), whereas starter price tiers in `assets/data/jb_spas.json` use `$` / `$$` / `$$$` strings.
- UI Material widgets import `package:material_ui/material_ui.dart` (`material_ui` wrapper dependency in `pubspec.yaml`) rather than `package:flutter/material.dart`.
- Always test narrow mobile typography scaling (`340px` width @ `1.25x` `TextScaler`) when updating `SpaCard`, filter bars, or detail footers in `test/widget_test.dart`.

## Known pitfalls

- Never use synthetic `555` placeholder phone numbers in `assets/data/jb_spas.json`; widget tests assert zero `555` entries and verified outlet fallbacks (`ExternalLinks.inquireOrContact`).
- `Spa.isOpenAt` and late-night checks must support past-midnight closing times (`closeMinutes <= openMinutes`, e.g. `11:00`–`05:00` or `00:00`).
- `ANDROID_KEYSTORE_*` GitHub Secrets are optional for CI test builds; CI warns when falling back to debug signing, which Play Console rejects for `.aab` uploads.

## Known pitfalls (from BMAD rounds)
- See `_bmad-output/ROUNDS.md` for round history, test-writing lessons and the backlog.
- Tests: reuse `loadedAssetSpas`; do not load assets inside `testWidgets`; keep new tests inside `main()` groups.
- Touch targets must be at least 44dp; verify layouts at 340px @ 1.25x text scale.
