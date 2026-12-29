---
id: 2
type: story
title: "Surface crossing badges on SpaCards and jump from Crossing tab"
parent: epic-cross-border-booking
covers: [E01-REQ-03]
okrs: [OKR-1]
invariants: [INV-1, INV-2]
context: [docs/DESIGN.md]
after: [1]
refined: true
hitl: false
risk: low
---

# Surface crossing badges on SpaCards and jump from Crossing tab

## Description

**What changes:** Display each spa's nearest Singapore–JB border checkpoint directly on `SpaCard` and wire a one-tap checkpoint route jump on `CrossingScreen`.

**UI integration:**
- `SpaCard` shows a compact pill (`Via Causeway` or `Via Tuas`) derived from `Spa.prefersTuasCrossing`.
- `CrossingScreen` provides an actionable button (`Browse All Causeway Spas` / `Browse All Tuas Spas`) that navigates cleanly back to Explore pre-filtered for the active `CheckpointSide`.

## Requirements

- **E01-REQ-03 (OKR-1) — Crossing Badge & Crossing-to-Explore Handoff:** WHEN rendering `SpaCard` or tapping the checkpoint CTA inside `CrossingScreen`, `JB SPALAH` shall render an accessible `Via Causeway` or `Via Tuas` badge matching `docs/DESIGN.md` tokens and switch to Explore with `SpaDirectoryController` filtered for that `CheckpointSide`.
- **E01-REQ-03 — Narrow Layout Safety:** IF viewport width is `340px` at `1.25x` font scale, THEN `SpaCard` and `CrossingScreen` shall wrap or ellipsize labels without throwing any `RenderFlex` overflow error.

## Invariants & Boundaries

- Binding invariants: `INV-1` (no analytics SDKs), `INV-2` (existing OneMotoring/Traffic links remain HTTPS-validated).
- Must not change: Existing district shortcut chips (`_causewayAreas` / `_tuasAreas`) on `CrossingScreen`.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E01-REQ-03 | Tap `Tuas 2nd Link` -> `Browse Tuas Spas` | Explore activates `Tuas Side` route filter and lists only `Via Tuas` spas | Widget test across Crossing & Explore |
| E01-REQ-03 | Render directory at `340px` width & `1.25x` text scale | Zero RenderFlex overflows on `SpaCard` pills | Widget overflow test |

Verify: Open Crossing tab, switch to Tuas 2nd Link, tap Browse Tuas Spas, and confirm Explore displays Tuas-side spas with Via Tuas pills.

## References

- parent — _bmad-output/epic-cross-border-booking/epic-cross-border-booking.md, section Requirements
- design — docs/DESIGN.md, section Components
