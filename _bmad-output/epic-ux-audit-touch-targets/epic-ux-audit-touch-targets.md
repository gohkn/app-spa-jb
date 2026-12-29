---
type: epic
title: UX Audit - Touch Targets
okrs: [OKR-1]
invariants: [INV-1]
sources: [lib/widgets/spa_card.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-shortlist-planner]
status: in-progress
refined: true
risk: low
---

# UX Audit - Touch Targets

## Description

BMAD Round 3 audits accessibility. Finding: the SpaCard heart button was about 35dp, below the 44dp minimum.

## Outcome

Primary card actions meet the 44dp touch-target guideline.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Touch targets at least 44dp | Heart about 35dp | Heart fixed | Heart fixed + test | All primary icon buttons audited | `test/widget_test.dart` Round 3 group | S1 |

## Invariants

- **INV-1 — No behaviour change beyond layout:** no new data collection or network use.

## Requirements

- **E03-REQ-01 (OKR-1) — Favourite Touch Target:** the SpaCard favourite button shall be at least 44x44dp and keep its semantic label.

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | Heart button 44dp + test | E03-REQ-01 | INV-1 | OKR-1 |

## Done when

- `tickets.py trace epic-ux-audit-touch-targets` is clean; tests pass. Shipped as v0.3.2 (`2699a11`).

## Boundaries

- Backlog (not done): semantic labels on Crossing and Info sheets, other small icon buttons in detail and map screens (`visualDensity.compact`), contrast re-check.

## Notes

- Decision (2026-12-29): scoped to the single highest-impact finding.
