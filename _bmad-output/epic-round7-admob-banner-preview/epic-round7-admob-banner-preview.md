---
type: epic
title: Round 7 - Google AdMob Banner & Dummy Preview Mode
okrs: [OKR-1]
invariants: [INV-1, INV-2]
sources: [pubspec.yaml, android/app/src/main/AndroidManifest.xml, lib/main.dart, lib/widgets/spa_ad_banner.dart, lib/screens/explore_screen.dart, lib/widgets/app_info_sheet.dart, docs/privacy-policy.html]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round6-smart-booking-map-rts-notes]
status: in-progress
refined: true
risk: low
---

# Round 7 - Google AdMob Banner & Dummy Preview Mode

## Description

Add Google AdMob (`google_mobile_ads`) banner ad support using Google's official test App ID and test Banner Ad Unit ID, paired with a realistic dummy ad preview banner (`SpaAdBanner`) so the user can immediately inspect the look and feel on Explore without a live AdMob account yet. Update `AppInfoSheet` and `docs/privacy-policy.html` to disclose ad/Advertising ID usage accurately.

## Outcome

Explore displays a non-intrusive bottom-pinned ad banner slot (live Google Test Ad on Android/iOS when loaded, realistic `Ad • Sponsored` preview card otherwise), ready for production AdMob IDs via `AndroidManifest.xml` and `--dart-define=ADMOB_BANNER_ID=...`.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | AdMob readiness & UI fit | No ad SDK or banner slot | `google_mobile_ads` + test IDs + dummy preview | + Explore bottom banner slot + Privacy disclosure | + 340px @ 1.25x tests pass & APK/AAB build green | `test/widget_test.dart` Round 7 group | S1, S2 |

## Invariants

- **INV-1 — Accurate Privacy & Ad Disclosure:** `app_info_sheet.dart` and `docs/privacy-policy.html` accurately disclose Google AdMob / Advertising ID usage.
- **INV-2 — HTTPS & Safe Link Scheme:** `ExternalLinks` continues to allow only `https://` and `tel:`.

## Requirements

- **E07-REQ-01 (OKR-1) — AdMob SDK & Test/Dummy Config:** `pubspec.yaml` shall include `google_mobile_ads`, `AndroidManifest.xml` shall include Google's official sample AdMob `APPLICATION_ID`, and `SpaAdBanner` shall support `--dart-define=ADMOB_BANNER_ID` with a clean dummy preview fallback.
- **E07-REQ-02 (OKR-1) — Explore Placement, Privacy Disclosure & Tests:** `ExploreScreen` shall render `SpaAdBanner` cleanly at the bottom without overlapping content or overflowing at 340px @ 1.25x scale, and `AppInfoSheet` + `docs/privacy-policy.html` shall document AdMob usage.

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | `google_mobile_ads`, `AndroidManifest.xml`, `main.dart` & `SpaAdBanner` | E07-REQ-01 | INV-1 | OKR-1 |
| **S2** | Explore banner slot, Privacy Policy / Info sheet updates & tests | E07-REQ-02 | INV-1, INV-2 | OKR-1 |

## Done when

- `uv run _bmad/method/scripts/tickets.py --project-root . trace epic-round7-admob-banner-preview` reports `clean: true`.
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` pass cleanly.
- Committed, pushed to `main`, and tagged `v0.7.0`.
