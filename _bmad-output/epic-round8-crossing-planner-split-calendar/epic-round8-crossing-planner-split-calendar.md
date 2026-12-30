---
type: epic
title: Round 8 - Crossing Planner, Saved Cams, Per-Pax Split & Calendar Reminder
okrs: [OKR-1, OKR-2]
invariants: [INV-1, INV-2]
sources: [lib/state/crossing_status_controller.dart, lib/screens/crossing_screen.dart, lib/screens/spa_detail_screen.dart, lib/utils/external_links.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round7-admob-banner-preview]
status: in-progress
refined: true
risk: low
---

# Round 8 - Crossing Planner, Saved Cams, Per-Pax Split & Calendar Reminder

## Description

Bring best-in-class features from SG-JB crossing apps and spa booking apps into JB SPALAH without compromising zero-PII:
1. Best Time to Cross peak-hour guide + interactive on-device Pre-Trip Border Checklist (MyICA QR, Passport, VEP/Autopass, Touch 'n Go).
2. Persisted default crossing side + pinned checkpoint camera on `CrossingScreen`.
3. Per-person all-in `S$` split (`allInRm / pax`) and 1-tap Google Calendar reminder URI (`https://calendar.google.com/calendar/render?...`) on `SpaDetailScreen`.

## Outcome

SG-to-JB visitors time their crossing better, track border essentials offline, pin their favorite checkpoint cam, split group costs cleanly per person, and save spa slots to their calendar in one tap.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Crossing planner & cam persistence | No peak guide, no checklist, no pinned cam | Peak guide + checklist + default side | + pinned cam sorting to top | All persisted in `SharedPreferences` & tested | `test/widget_test.dart` Round 8 group | S1 |
| OKR-2 | Group split & calendar reminder | Total only, no calendar action | Per-pax `S$` split + Calendar URL | + 44dp Calendar button in SpaDetailScreen | All tested at 340px @ 1.25x scale | `test/widget_test.dart` Round 8 group | S2 |

## Invariants

- **INV-1 — Zero External Tracking & Local-Only State:** Checklist, default side, and pinned camera stay in `SharedPreferences` only; zero analytics or PII.
- **INV-2 — HTTPS & Safe Link Scheme:** Calendar reminder uses validated `https://calendar.google.com/...` only.

## Requirements

- **E08-REQ-01 (OKR-1) — Peak Timing, Checklist & Pinned Cam:** `CrossingStatusController` shall optionally persist `selectedSide`, `pinnedCameraId`, and border checklist items in `SharedPreferences`, and `CrossingScreen` shall render the Best Time to Cross guide, interactive checklist, and 44dp pin button on each camera card.
- **E08-REQ-02 (OKR-2) — Per-Person Split & Calendar Reminder:** `SpaDetailScreen` shall display per-person `S$` split when `pax > 1` or ride add-on is active, and `ExternalLinks.buildCalendarUrl` / `openCalendarReminder` shall open a pre-filled Google Calendar event via HTTPS.

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | CrossingStatusController persistence + CrossingScreen timing, checklist & pin UI | E08-REQ-01 | INV-1 | OKR-1 |
| **S2** | Per-person all-in S$ split, Calendar URL/button & Round 8 tests | E08-REQ-02 | INV-1, INV-2 | OKR-2 |

## Done when

- `uv run _bmad/method/scripts/tickets.py --project-root . trace epic-round8-crossing-planner-split-calendar` reports `clean: true`.
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` pass cleanly.
- Committed, pushed to `main`, and tagged `v0.8.0`.
