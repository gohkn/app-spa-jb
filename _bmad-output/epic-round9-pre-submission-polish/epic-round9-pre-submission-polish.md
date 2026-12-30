---
type: epic
title: Round 9 - Pre-Submission Polish & Store Readiness
okrs: [OKR-1]
invariants: [INV-1, INV-2]
sources: [lib/widgets/spa_ad_banner.dart, lib/widgets/app_info_sheet.dart, lib/state/spa_directory_controller.dart, lib/screens/explore_screen.dart, lib/app.dart, lib/main.dart, docs/PLAY_STORE_CHECKLIST.md, docs/app-ads.txt]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round8-crossing-planner-split-calendar]
status: in-progress
refined: true
risk: low
---

# Round 9 - Pre-Submission Polish & Store Readiness

## Description

Prepare JB SPALAH for Google Play Closed Testing and Production submission:
1. Collapse `SpaAdBanner` (`SizedBox.shrink()`) in release builds when no live AdMob ad is loaded so reviewers never see placeholder text.
2. Sync `docs/PLAY_STORE_CHECKLIST.md` with AdMob/Data Safety/2D pixel icon details and add a `docs/app-ads.txt` template.
3. Add **Share JB SPALAH** and **Report / Suggest a Spa** actions in `AppInfoSheet`, plus a 1-time on-device welcome sheet on first launch.

## Outcome

The release build has zero placeholder UI, accurate Play Store documentation, user feedback/share actions, and a welcoming first-launch experience.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Store submission readiness | Dummy ad text in release, outdated checklist, no share/report/welcome | Release-safe ad banner + synced docs | + Share/Report in Info sheet + 1-time Welcome sheet | All tested at 340px @ 1.25x & CI green | `test/widget_test.dart` Round 9 group | S1, S2 |

## Invariants

- **INV-1 — Zero External Tracking & Local-Only State:** Welcome-seen flag stays in `SharedPreferences` only.
- **INV-2 — HTTPS & Safe Link Scheme:** Report/Suggest link uses validated `https://github.com/gohkn/app-spa-jb/issues/new`.

## Requirements

- **E09-REQ-01 (OKR-1) — Release-Safe AdBanner & Store Docs:** `SpaAdBanner` shall collapse cleanly (`SizedBox.shrink()`) in release builds (`kReleaseMode`) when no live ad is loaded, `docs/app-ads.txt` template shall exist, and `docs/PLAY_STORE_CHECKLIST.md` shall reflect AdMob + Data Safety.
- **E09-REQ-02 (OKR-1) — Share & Report Actions:** `AppInfoSheet` shall provide 44dp **Share JB SPALAH** (clipboard copy) and **Report / Suggest a Spa** (HTTPS link) buttons.
- **E09-REQ-03 (OKR-1) — First-Launch Welcome Sheet:** `SpaDirectoryController` shall persist `hasSeenWelcome` in `SharedPreferences`, and `ExploreScreen` (when `enableWelcomePrompt: true`) shall display a 1-time welcome sheet.

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | Release-safe SpaAdBanner, app-ads.txt & synced PLAY_STORE_CHECKLIST.md | E09-REQ-01 | INV-1 | OKR-1 |
| **S2** | Share/Report in AppInfoSheet, 1-time Welcome sheet & Round 9 tests | E09-REQ-02, E09-REQ-03 | INV-1, INV-2 | OKR-1 |

## Done when

- `uv run _bmad/method/scripts/tickets.py --project-root . trace epic-round9-pre-submission-polish` reports `clean: true`.
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` pass cleanly.
- Committed, pushed to `main`, and tagged `v0.9.0`.
