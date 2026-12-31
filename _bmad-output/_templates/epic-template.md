---
type: epic
title: Round XX - <Short Title>
okrs: [OKR-1]
invariants: [INV-1, INV-2]
sources: [lib/screens/explore_screen.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round11-body-intake-payment-guide]
status: in-progress
refined: true
risk: low
---

# Round XX - <Short Title>

## Description

<1-3 sentences describing the round's goal, user value, and scope.>

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | <Metric> | <Current state> | <Minimum> | <Target> | <Stretch + 340px @ 1.25x & CI green> | `test/widget_test.dart` Round XX group | S1 |

## Invariants

- **INV-1 — Zero External Tracking & Local-Only State:** All user state stays in `SharedPreferences` only; zero PII or custom analytics.
- **INV-2 — HTTPS & Safe Link Scheme:** Only `https://` and `tel:` URLs via `ExternalLinks` are permitted.

## Requirements

- **EXX-REQ-01 (OKR-1) — <Requirement Title>:** <Clear testable requirement (`INV-1`).>

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | <Story title> | EXX-REQ-01 | INV-1, INV-2 | OKR-1 |

## Done when

- `bash scripts/bmad_check.sh` reports all epics `clean: true`.
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` pass cleanly.
- Version bumped in `pubspec.yaml`, `CHANGELOG.md` & `_bmad-output/ROUNDS.md` updated, and `v*` tag CI release green.
