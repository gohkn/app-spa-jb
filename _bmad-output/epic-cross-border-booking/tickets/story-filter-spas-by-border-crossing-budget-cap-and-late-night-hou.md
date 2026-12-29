---
id: 1
type: story
title: "Filter spas by border crossing, budget cap, and late-night hours"
parent: epic-cross-border-booking
covers: [E01-REQ-01, E01-REQ-02]
okrs: [OKR-1]
invariants: [INV-1]
context: [docs/DESIGN.md, AGENTS.md]
after: []
refined: true
hitl: false
risk: low
---

# Filter spas by border crossing, budget cap, and late-night hours

## Description

**What changes:** Add cross-border checkpoint filtering, price ceiling filtering, and late-night filtering to `Spa`, `SpaDirectoryController`, and `ExploreScreen`.

**Discovery controls:**
- `Spa.isOpenLate`: identifies outlets closing at/after `23:00` or past midnight (`00:00`–`06:00`).
- `SpaDirectoryController`: supports `SpaCrossingFilter` (`all`, `causeway`, `tuas`), optional `maxBudgetRm` (`150`, `220`), and `openLateOnly`.
- `ExploreScreen`: exposes compact, theme-compliant chips and resets cleanly alongside area/search filters.

## Requirements

- **E01-REQ-01 — Crossing Route Filter:** WHEN the user selects `All Routes`, `Causeway Side`, or `Tuas Side` in Explore filters, `SpaDirectoryController` shall filter `filteredSpas` using `Spa.prefersTuasCrossing` and return `true` from `hasActiveFilters` while non-default.
- **E01-REQ-02 (OKR-1) — Budget Cap & Open Late Filters:** WHEN the user applies a `maxBudgetRm` threshold (`Under RM 150` or `Under RM 220`) or toggles `Open Late`, `SpaDirectoryController` shall keep only outlets with `minPriceRm <= maxBudgetRm` and/or `Spa.isOpenLate`, and clear every filter when `resetFilters()` is invoked.

## Invariants & Boundaries

- Binding invariants: `INV-1` (zero third-party tracking; filter state remains local in memory).
- Must not change: Area filter ordering (`SpaDirectoryController.preferredAreaOrder`) and live `ExchangeRateController` banner behavior.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E01-REQ-01 | Select `Tuas Side` on Explore | Only Tuas-side spas remain (`prefersTuasCrossing == true`); `hasActiveFilters == true` | Controller unit & widget test |
| E01-REQ-02 | Select `Under RM 150` + `Open Late`, then `Reset filters` | Intersected late-night venues `<= RM 150` shown, then restored cleanly | Controller unit & widget test |

Verify: In Explore, select Causeway Side, Under RM 150, and Open Late, confirm filtered outlet count updates accurately, then tap Reset filters.

## References

- parent — _bmad-output/epic-cross-border-booking/epic-cross-border-booking.md, section Requirements
- design — docs/DESIGN.md, section Layout & Spacing
- agent-context — AGENTS.md, section Known pitfalls
