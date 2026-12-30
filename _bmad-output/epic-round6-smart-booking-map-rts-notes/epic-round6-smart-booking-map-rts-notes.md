---
type: epic
title: Round 6 - Smart Inquiry, CIQ Distance, Map Landmarks, RTS Preview, Notes & Counter Card
okrs: [OKR-1, OKR-2]
invariants: [INV-1, INV-2]
sources: [lib/models/spa.dart, lib/state/spa_directory_controller.dart, lib/utils/external_links.dart, lib/widgets/spa_card.dart, lib/screens/map_screen.dart, lib/screens/crossing_screen.dart, lib/screens/spa_detail_screen.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round5-venue-trust-enrichment]
status: in-progress
refined: true
risk: low
---

# Round 6 - Smart Inquiry, CIQ Distance, Map Landmarks, RTS Preview, Notes & Counter Card

## Description

Deliver all five Round 6 enhancements:
1. Smart inquiry preferences (therapist gender & private/lockable room) + last-start cutoff check (`fitsBeforeClose`).
2. Straight-line distance from JB Sentral CIQ / Tuas 2nd Link on `SpaCard` & `MapScreen`, plus checkpoint/RTS landmark pins on `MapScreen`.
3. Feb 2027 RTS Link (Woodlands North <-> Bukit Chagar) preview card on `CrossingScreen`.
4. On-device private "My Spa Note" per venue persisted in `SharedPreferences`.
5. Offline "Show Receptionist" card (EN / 中文 / BM) on `SpaDetailScreen`.

## Outcome

SG-to-JB visitors get accurate checkpoint distances, RTS Link context, safer/clearer booking inquiries, personal therapist notes, and a multilingual counter card—100% offline-capable and zero-PII.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Cross-border & booking readiness | No CIQ distance, no RTS preview, no therapist/room inquiry options | Distance + RTS preview + inquiry options | + last-start check + map landmark pins | All verified in unit & widget tests | `test/widget_test.dart` Round 6 group | S1, S2 |
| OKR-2 | Repeat-visit & counter clarity | No personal notes, no multilingual counter card | On-device notes persisted + counter sheet | + pressure toggle + 340px @ 1.25x clean | Zero analyzer issues & all tests pass | `test/widget_test.dart` Round 6 group | S3 |

## Invariants

- **INV-1 — Zero External Tracking & Local-Only State:** Notes and preferences stay in `SharedPreferences` / memory only; zero analytics or PII.
- **INV-2 — HTTPS & Safe Link Scheme:** `ExternalLinks` continues to allow only `https://` and `tel:`.

## Requirements

- **E06-REQ-01 (OKR-1) — Checkpoint Distance & Map Pins:** `Spa` shall compute `distanceKmFromCheckpoint()` / `checkpointDistanceLabel` (CIQ vs Tuas), surfaced on `SpaCard` and `MapScreen`, and `MapScreen` shall render landmark pins for JB Sentral CIQ, Bukit Chagar RTS, and Tuas 2nd Link.
- **E06-REQ-02 (OKR-1) — RTS Link Preview:** `CrossingScreen` shall include an RTS Link (Feb 2027) preview card with fare/time info and a shortcut to Causeway/CIQ spas.
- **E06-REQ-03 (OKR-1) — Smart Inquiry & Last-Start Cutoff:** `Spa.fitsBeforeClose` shall warn when selected duration runs close to closing time, and `ExternalLinks.buildInquiryMessage` + `SpaDetailScreen` shall support therapist gender and private/lockable room preferences.
- **E06-REQ-04 (OKR-2) — On-Device Spa Notes:** `SpaDirectoryController` shall persist per-spa private notes in `SharedPreferences` and `SpaDetailScreen` shall allow viewing/editing them.
- **E06-REQ-05 (OKR-2) — Multilingual Counter Card:** `SpaDetailScreen` shall offer an offline EN / 中文 / BM "Show Receptionist" sheet with treatment, pax, pressure, and room summary.

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | CIQ/Tuas distance, Map landmark pins & Crossing RTS preview | E06-REQ-01, E06-REQ-02 | INV-1 | OKR-1 |
| **S2** | Smart inquiry preferences & last-start cutoff check | E06-REQ-03 | INV-1, INV-2 | OKR-1 |
| **S3** | On-device Spa Notes, EN/中文/BM Counter Card & tests | E06-REQ-04, E06-REQ-05 | INV-1 | OKR-2 |

## Done when

- `uv run _bmad/method/scripts/tickets.py --project-root . trace epic-round6-smart-booking-map-rts-notes` reports `clean: true`.
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` pass cleanly.
- Committed, pushed to `main`, and tagged `v0.6.0`.
