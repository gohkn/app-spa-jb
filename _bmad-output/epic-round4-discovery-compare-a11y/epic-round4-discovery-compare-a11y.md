---
type: epic
title: Round 4 - Access Filters, Shortlist Compare, Trip Cost & Accessibility
okrs: [OKR-1, OKR-2]
invariants: [INV-1, INV-2]
sources: [lib/models/spa.dart, lib/state/spa_directory_controller.dart, lib/screens/explore_screen.dart, lib/screens/favorites_screen.dart, lib/screens/spa_detail_screen.dart, lib/screens/map_screen.dart, lib/screens/crossing_screen.dart, lib/widgets/app_info_sheet.dart, lib/utils/shortlist.dart, lib/utils/external_links.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-ux-audit-touch-targets]
status: in-progress
refined: true
risk: low
---

# Round 4 - Access Filters, Shortlist Compare, Trip Cost & Accessibility

## Description

Combine high-impact SG-to-JB spa-goer features (Option A: Access/Vibe filter chips, Side-by-side Shortlist Compare, All-in Grab/Bus trip cost toggle) with the BMAD accessibility & persistence backlog (Option C: 44dp touch targets on compact icon buttons, semantic labels on Crossing & Info sheets, contrast polish on `emeraldSoft`, and persistent shortlist sort).

## Outcome

Users filter spas by getting-there access (`Walkable CIQ`, `Mall / Parking`, `Couples Suite`), compare up to 3 shortlisted spas side-by-side with persistent sort order, estimate all-in trip spend including transport, and navigate every primary control with 44dp targets and clear screen-reader labels.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Discovery, Compare & Trip Cost Utility | No access filter, list-only shortlist, spa-only cost | Access filter + compare view + trip cost toggle | + persistent sort + inquiry includes transport | All tested at 340px @ 1.25x scale | `test/widget_test.dart` Round 4 group | S1, S2 |
| OKR-2 | Accessibility & Contrast Compliance | Compact `<44dp` icon buttons, missing semantics on Crossing/Info | 44dp targets on detail/map icon buttons | + semantic labels + `emeraldSoft` contrast fix | Zero analyzer issues & all widget tests pass | `test/widget_test.dart` Round 4 group | S3 |

## Invariants

- **INV-1 — Zero External Tracking & Local-Only State:** Shortlist sort preference and transport add-on stay on-device only; zero analytics or PII.
- **INV-2 — HTTPS & Safe Link Scheme:** `ExternalLinks` continues to allow only `https://` and `tel:`.

## Requirements

- **E04-REQ-01 (OKR-1) — Access & Vibe Filter:** WHEN a user selects `Walkable CIQ`, `Mall / Parking`, or `Couples Suite` in Explore, `SpaDirectoryController` shall filter `filteredSpas` accordingly and clear it in `resetFilters()`.
- **E04-REQ-02 (OKR-1) — Shortlist Compare & Persistent Sort:** WHEN viewing `Saved Spas`, users shall toggle a side-by-side Compare view (up to 3 spas: entry RM/S\$, crossing, hours, couples suite, access) and their `ShortlistSort` choice shall persist in `SharedPreferences`.
- **E04-REQ-03 (OKR-1) — All-In Trip Cost Toggle:** WHEN a user picks a `+ Grab / Bus` add-on (`RM 0`, `RM 15`, `RM 30`) in `SpaDetailScreen`, the estimator and inquiry builder shall reflect the all-in `RM` and `S$` total.
- **E04-REQ-04 (OKR-2) — 44dp Targets, Semantics & Contrast:** Compact icon buttons in `SpaDetailScreen` and `MapScreen` shall meet 44x44dp minimum size, `CrossingScreen` and `AppInfoSheet` shall expose clear semantic labels/tooltips, and text on `emeraldSoft` shall meet readable contrast.

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | Access/Vibe filter in controller & Explore | E04-REQ-01 | INV-1 | OKR-1 |
| **S2** | Shortlist Compare view, persistent sort & Trip Cost toggle | E04-REQ-02, E04-REQ-03 | INV-1, INV-2 | OKR-1 |
| **S3** | 44dp targets, Crossing/Info semantics, contrast fix & tests | E04-REQ-04 | INV-1 | OKR-2 |

## Done when

- `uv run _bmad/method/scripts/tickets.py --project-root . trace epic-round4-discovery-compare-a11y` reports `clean: true`.
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` pass cleanly.
- Committed, pushed to `main`, and tagged `v0.4.0`.

## Boundaries

- Non-goal: Cloud sync, user accounts, or live Grab API calls.
