---
type: epic
title: Saved Spas Shortlist Planner
okrs: [OKR-1]
invariants: [INV-1]
sources: [lib/screens/favorites_screen.dart, lib/utils/shortlist.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-cross-border-booking]
status: in-progress
refined: true
risk: low
---

# Saved Spas Shortlist Planner

## Description

Users who save several spas had no way to compare them or share the list. BMAD Round 2 adds budget summary, sorting and a copy-to-clipboard shortlist on the Saved Spas screen.

## Outcome

Users see the entry-price range of their shortlist (RM and approx. S$), reorder it by price or area, and paste it into a chat.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Shortlist usefulness | Plain list only | Budget range shown | Budget + sort + copy | Same, covered by unit tests | `test/widget_test.dart` Round 2 group | S1 |

## Invariants

- **INV-1 — Zero External Tracking:** shortlist text is built on-device and only copied to the clipboard; no network, no analytics.

## Requirements

- **E02-REQ-01 (OKR-1) — Budget Summary:** WHEN the shortlist has priced spas, the Saved Spas screen shall show the min and max entry price in RM and approx. S$.
- **E02-REQ-02 (OKR-1) — Sort & Copy:** WHEN a user picks Saved order, Cheapest or By area, or taps Copy shortlist, the list shall reorder or a numbered plain-text list shall be copied.

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | Shortlist budget, sort and copy | E02-REQ-01, E02-REQ-02 | INV-1 | OKR-1 |

## Done when

- `tickets.py trace epic-shortlist-planner` is clean; analyze clean; tests pass. Shipped as v0.3.1 (`19cca04`).

## Boundaries

- Non-goal: accounts or cloud sync of shortlists.

## Notes

- Decision (2026-12-29): user approved Round 2 ("Yes please proceed").
