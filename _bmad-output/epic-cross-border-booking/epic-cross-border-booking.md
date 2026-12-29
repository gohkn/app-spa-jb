---
type: epic
title: Cross-Border Discovery & Multi-Pax Spa Booking Upgrade
okrs: [OKR-1, OKR-2]
invariants: [INV-1, INV-2]
sources: [AGENTS.md, lib/models/spa.dart, lib/state/spa_directory_controller.dart, lib/screens/explore_screen.dart, lib/screens/crossing_screen.dart, lib/screens/spa_detail_screen.dart, lib/utils/external_links.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: []
status: in-progress
refined: true
risk: low
---

# Cross-Border Discovery & Multi-Pax Spa Booking Upgrade

## Description

Day-trippers traveling between Singapore and Johor Bahru check live Woodlands Causeway and Tuas Second Link conditions before picking a spa, need to filter spas cleanly by budget and late-night hours, and frequently book multi-guest sessions (couples or friends). This BMAD Round 1 enhancement epic upgrades cross-border discovery across Explore, `CrossingScreen`, and `SpaCard`, and adds a 1–4 pax visit estimator with pre-filled WhatsApp and clipboard inquiry messages in `SpaDetailScreen`.

## Outcome

Malaysians and Singaporeans filter Johor Bahru spas by checkpoint route, MYR budget cap, and late-night closing hours, jump straight from live LTA camera tabs to matching spas, and generate ready-to-send 1–4 guest inquiry messages with accurate MYR and live SGD totals.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Cross-border & night discovery filter precision | Area + text search only (0 route/budget/late filters) | Causeway/Tuas route filter functional | Route + budget cap + Open Late filters live + Crossing shortcut | All filters interoperate cleanly at 340px @ 1.25x font scale with tests | Automated unit + widget filter tests (`test/widget_test.dart`) | S1, S2 |
| OKR-2 | Inquiry completeness & multi-pax estimate fidelity | Single-pax WhatsApp link with service names only | Pax multiplier updates MYR/SGD estimate | 1–4 pax + slot formatted in WhatsApp link & clipboard copy | 100% pass across 1–4 pax math, WhatsApp URI, and clipboard fallback tests | Automated unit + widget tests (`test/widget_test.dart`) | S3 |

## Invariants

- **INV-1 — Zero External Tracking & Local-Only State:** `JB SPALAH` shall hold filter state, guest count, and optional session preferences in memory or on-device storage only with zero third-party analytics or personal data collection.
- **INV-2 — HTTPS & Safe Link Scheme:** `ExternalLinks` shall allow only validated `https://` and `tel:` schemes (`android:usesCleartextTraffic="false"`), refusing malformed or non-HTTPS links safely.

## Requirements

- **E01-REQ-01 — Crossing Route Filter:** WHEN a user chooses `All Routes`, `Causeway Side`, or `Tuas Side` in Explore filters, `SpaDirectoryController` shall filter `filteredSpas` using `Spa.prefersTuasCrossing` and mark `hasActiveFilters` true whenever a non-default route filter is active.
- **E01-REQ-02 (OKR-1) — Budget Cap & Open Late Filters:** WHEN a user chooses a max price cap (`Under RM 150`, `Under RM 220`, or any budget) or toggles `Open Late`, `SpaDirectoryController` shall intersect matching spas (`minPriceRm <= maxBudgetRm` and `Spa.isOpenLate` where closing is `>= 23:00` or past midnight `<= 06:00`), and clear all filters cleanly in `resetFilters()`.
- **E01-REQ-03 (OKR-1) — Crossing Badge & Crossing-to-Explore Handoff:** WHEN rendering a `SpaCard` or tapping the checkpoint CTA inside `CrossingScreen`, `JB SPALAH` shall display a crisp `Via Causeway` or `Via Tuas` badge on each card and switch from `CrossingScreen` to Explore pre-filtered for the active `CheckpointSide`.
- **E01-REQ-04 — Multi-Pax Estimator & Session Preference:** WHEN a user selects 1 to 4 guests (`pax`) and an optional preferred session timing inside `SpaDetailScreen`, the Treatment Menu and sticky bottom estimator bar shall update total MYR and live converted `S$` dynamically (`perGuestRm * pax`).
- **E01-REQ-05 (OKR-2) — Pre-Filled Inquiry Builder & Clipboard Fallback:** WHEN a user taps `Inquire`, `Book Online`, `Call`, or `Copy` in `SpaDetailScreen`'s sticky estimator bar, `ExternalLinks.buildInquiryMessage` and `ExternalLinks.inquireOrContact` shall include venue name, selected treatments, guest count, preferred slot, and estimated `RM` / `≈ S$` cost; IF the venue lacks WhatsApp, THEN `SpaDetailScreen` shall still allow one-tap clipboard copy of the formatted booking summary alongside Website or Call.
- **E01-REQ-06 — Narrow Layout & Verification Gate:** WHEN `flutter test` executes, automated unit and widget tests shall verify `Spa.isOpenLate`, route/budget/late filtering, `CrossingScreen` route filtering, `1–4 pax` estimator + inquiry builder output, and zero horizontal overflow on `340px` width at `1.25x` font scale.

## Story Coverage Matrix

| Story | Chunky Vertical Slice | Requirements Covered | Binding Invariants | OKRs Moved |
| --- | --- | --- | --- | --- |
| **S1** | Crossing route, budget cap & Open Late discovery filters | E01-REQ-01, E01-REQ-02 | INV-1 | OKR-1 |
| **S2** | `SpaCard` crossing badge & `CrossingScreen` route shortcut | E01-REQ-03 | INV-1, INV-2 | OKR-1 |
| **S3** | 1–4 pax estimator, session preference, WhatsApp/copy inquiry & tests | E01-REQ-04, E01-REQ-05, E01-REQ-06 | INV-1, INV-2 | OKR-2 |

## Done when

- `uv run _bmad/method/scripts/tickets.py --project-root . trace epic-cross-border-booking` reports zero uncovered IDs or missing contexts (`clean: true`).
- All three stories (`S1`–`S3`) are implemented across `lib/` matching `docs/DESIGN.md` tokens (`AppColors`).
- `bash scripts/setup.sh --verify` passes formatting, `flutter analyze`, and all unit + widget tests cleanly.
- `flutter build appbundle --release` and `flutter build apk --release` succeed without regressions.

## Boundaries

- Non-goal: Live server-side reservation APIs or user login accounts (explicitly excluded to preserve zero-PII Play Store posture).
- Non-goal: Paid third-party analytics or crash reporting SDKs (`INV-1`).

## References

- [design — docs/DESIGN.md, Components & Colors](docs/DESIGN.md)
- [agent-context — AGENTS.md, Conventions & Known pitfalls](AGENTS.md)
- [parent-code — lib/state/spa_directory_controller.dart](lib/state/spa_directory_controller.dart)
- [parent-code — lib/screens/spa_detail_screen.dart](lib/screens/spa_detail_screen.dart)

## Notes

- Decision (2026-12-29): Confirmed via interactive prompt with user to adopt `monorepo` topology, `docs/DESIGN.md` as `core-tools.design_system`, and Cross-Border & Booking Upgrade as Enhancement Round 1.
