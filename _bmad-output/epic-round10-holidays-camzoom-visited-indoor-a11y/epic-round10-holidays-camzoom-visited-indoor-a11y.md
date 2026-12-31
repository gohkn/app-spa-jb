---
type: epic
title: Round 10 - SG/Johor Holidays, Camera Zoom, Visited Log, Indoor Filter & A11y
okrs: [OKR-1]
invariants: [INV-1, INV-2]
sources: [lib/data/sg_jb_holidays.dart, lib/screens/crossing_screen.dart, lib/state/spa_directory_controller.dart, lib/models/spa.dart, lib/widgets/spa_card.dart, lib/screens/explore_screen.dart, lib/screens/spa_detail_screen.dart, lib/screens/map_screen.dart, lib/widgets/app_info_sheet.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round9-pre-submission-polish]
status: done
refined: true
risk: low
---

# Round 10 - SG/Johor Holidays, Camera Zoom, Visited Log, Indoor Filter & A11y

## Description

Ship five high-value cross-border & discovery enhancements for **JB SPALAH** (`1.9.0+14` / `v0.10.0`) before Play Store submission, keeping 100% on-device privacy (`INV-1`) and `340px @ 1.25x` layout resilience.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Cross-border planning & discovery depth | No holiday jam alert, no camera zoom, no visit log, no indoor filter | Holiday alert + camera zoom | + Visited log, personal rating, Recently Viewed, Indoor filter | All 5 shipped + 44dp/Semantics audit at 340px @ 1.25x | `test/widget_test.dart` Round 10 group | S1, S2 |

## Invariants

- **INV-1 — Zero External Tracking & Local-Only State:** Holiday calendar is bundled offline; visited IDs, personal ratings, and recently viewed IDs stay in `SharedPreferences` only.
- **INV-2 — HTTPS & Safe Link Scheme:** Camera zoom loads existing validated HTTPS LTA snapshot URLs only.

## Requirements

- **E10-REQ-01 (OKR-1) — SG & Johor Public Holidays Jam Alert:** Surface upcoming Singapore & Johor state public holidays in `CrossingScreen` with `High Jam Soon` / `Long Weekend` badges (`INV-1`).
- **E10-REQ-02 (OKR-1) — Pinch-to-Zoom Traffic Camera Viewer:** Tapping any live Woodlands/Tuas camera image in `CrossingScreen` opens a full-screen `InteractiveViewer` modal (`1.0x–4.0x` zoom).
- **E10-REQ-03 (OKR-1) — Visited Stamp, Personal Rating & Recently Viewed:** Persist on-device `visitedIds`, 1–5★ personal rating, and up to 6 recently viewed spa IDs in `SpaDirectoryController`; surface on `SpaDetailScreen`, `SpaCard`, and `ExploreScreen` (`INV-1`).
- **E10-REQ-04 (OKR-1) — Rainy-Day / Indoor Mall Filter:** Add `Spa.isIndoorOrMall` and `indoorMallOnly` filter chip in `SpaDirectoryController` and `ExploreScreen`.
- **E10-REQ-05 (OKR-1) — 44dp Touch-Target & Semantics Audit:** Ensure chips/buttons on `SpaDetailScreen` and `MapScreen` meet `>= 44dp` touch targets and add `Semantics` labels on `CrossingScreen` and `AppInfoSheet`.

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | SG & Johor Public Holidays Jam Alert & Pinch-to-Zoom Camera Viewer | E10-REQ-01, E10-REQ-02 | INV-1 | OKR-1 |
| **S2** | Visited Stamp, Personal Rating, Recently Viewed, Indoor Filter & A11y Audit | E10-REQ-03, E10-REQ-04, E10-REQ-05 | INV-1, INV-2 | OKR-1 |

## Done when

- `uv run _bmad/method/scripts/tickets.py --project-root . trace epic-round10-holidays-camzoom-visited-indoor-a11y` reports `clean: true`.
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` pass cleanly (`40/40`).
- Committed, pushed to `main`, and tagged `v0.10.0`.
