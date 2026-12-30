---
type: epic
title: Round 10 - SG/Johor Holidays, Camera Zoom, Visited Log, Indoor Filter & A11y
okrs: [OKR-1]
invariants: [INV-1, INV-2]
sources: [lib/data/sg_jb_holidays.dart, lib/screens/crossing_screen.dart, lib/state/spa_directory_controller.dart, lib/models/spa.dart, lib/widgets/spa_card.dart, lib/screens/explore_screen.dart, lib/screens/spa_detail_screen.dart, lib/screens/map_screen.dart, lib/widgets/app_info_sheet.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round9-pre-submission-polish]
status: in-progress
refined: true
risk: low
---

# Round 10 - SG/Johor Holidays, Camera Zoom, Visited Log, Indoor Filter & A11y

## Goal
Ship five high-value cross-border & discovery enhancements for **JB SPALAH** (`1.9.0+14` / `v0.10.0`) before Play Store submission, keeping 100% on-device privacy (`INV-1`) and 340px @ 1.25x layout resilience.

## Requirements
- **E10-REQ-01**: Surface upcoming Singapore & Johor state public holidays in `CrossingScreen` with a High-Jam / Book-Early indicator for upcoming dates (`INV-1`).
- **E10-REQ-02**: Tapping any Woodlands/Tuas camera image in `CrossingScreen` opens a full-screen `InteractiveViewer` modal with pinch-to-zoom, timestamp, and camera switcher.
- **E10-REQ-03**: Persist on-device `visited` status, optional 1–5★ personal rating, and recently viewed spa IDs in `SpaDirectoryController`; surface on `SpaDetailScreen`, `SpaCard`, and `ExploreScreen` (`INV-1`).
- **E10-REQ-04**: Add an `indoorMallOnly` filter chip in `SpaDirectoryController` and `ExploreScreen` for covered mall / CIQ-linked spas.
- **E10-REQ-05**: Audit icon buttons on `SpaDetailScreen` and `MapScreen` to meet >= 44dp touch targets and add `Semantics` labels on `CrossingScreen` and `AppInfoSheet`.
