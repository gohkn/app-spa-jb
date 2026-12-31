---
type: epic
title: Round 12 - Expanded JB Directory, Quick Match & Exploration Progress
okrs: [OKR-1]
invariants: [INV-1, INV-2]
sources: [assets/data/jb_spas.json, lib/state/spa_directory_controller.dart, lib/screens/explore_screen.dart, lib/screens/favorites_screen.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round11-body-intake-payment-guide]
status: done
refined: true
risk: low
---

# Round 12 - Expanded JB Directory, Quick Match & Exploration Progress

## Description

Expand **JB SPALAH**'s curated directory from 12 to 18 verified Johor Bahru spas, add a 1-tap **Goal-Based Quick Match** ("What do you need today?") strip on `ExploreScreen`, and add a **New to Me** (`unvisitedOnly`) discovery filter plus an on-device **X / N JB Spas Explored** progress badge.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Directory breadth & discovery speed | 12 venues, multi-step filter taps, no unvisited filter | 18 verified venues | + 1-tap Quick Match mood presets | + New-to-Me filter & Explored progress at 340px @ 1.25x & CI green | `test/widget_test.dart` Round 12 group | S1, S2 |

## Invariants

- **INV-1 — Zero External Tracking & Local-Only State:** Expanded dataset is bundled offline; Quick Match & exploration progress run 100% on-device.
- **INV-2 — HTTPS & Safe Link Scheme:** All new venue URLs/phones follow verified non-placeholder `tel:` / `https://` rules.

## Requirements

- **E12-REQ-01 (OKR-1) — Expand Curated JB Directory:** Expand `assets/data/jb_spas.json` from 12 to 18 verified JB spas across existing districts without `555` placeholder phones (`INV-1`, `INV-2`).
- **E12-REQ-02 (OKR-1) — Goal-Based Quick Match Strip:** Add a 1-tap **What do you need today?** preset strip on `ExploreScreen` (*Deep Muscle*, *Foot Reflexology*, *Couples Suite*, *Late-Night*, *Rainy-Day Mall*).
- **E12-REQ-03 (OKR-1) — New-to-Me Filter & Exploration Progress:** Add `unvisitedOnly` filtering in `SpaDirectoryController` and surface a **New to Me** chip + **X / N Explored** progress pill on `ExploreScreen` / `FavoritesScreen` (`INV-1`).

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | Expand curated JB spa dataset to 18 verified outlets | E12-REQ-01 | INV-1, INV-2 | OKR-1 |
| **S2** | Goal-Based Quick Match, New-to-Me filter & Exploration Progress | E12-REQ-02, E12-REQ-03 | INV-1 | OKR-1 |

## Done when

- `bash scripts/bmad_check.sh` reports all epics `clean: true`.
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` pass cleanly.
- Version bumped in `pubspec.yaml`, `CHANGELOG.md` & `_bmad-output/ROUNDS.md` updated, and `v0.12.0` tag CI release green.
