---
type: epic
title: Round 5 - Venue Data & Trust Enrichment
okrs: [OKR-1]
invariants: [INV-1, INV-2]
sources: [assets/data/jb_spas.json, lib/models/spa.dart, lib/screens/spa_detail_screen.dart, lib/widgets/spa_card.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round4-discovery-compare-a11y]
status: in-progress
refined: true
risk: low
---

# Round 5 - Venue Data & Trust Enrichment

## Description

SG-to-JB spa-goers look for verified WhatsApp booking, 2-way shuttle or mall parking clarity, pay-per-visit transparency (no hard-sell packages), and nearby JB day-trip food/mall pairings. Round 5 enriches `jb_spas.json` and `Spa` with `shuttleInfo`, `parkingInfo`, `nearbyPairings`, `payPerVisit`, and verified `whatsapp` numbers, and surfaces a **Getting There & Trust** section on `SpaDetailScreen` plus a shuttle/WhatsApp cue on `SpaCard`.

## Outcome

Users see verified WhatsApp booking (expanded from 2 to 4 outlets), transport/parking guidance, pay-per-visit trust badges, and nearby JB day-trip pairings directly on every spa detail page.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Venue trust & day-trip readiness | 2/12 WhatsApp, no shuttle/parking/pairings fields | Model + JSON enriched for all 12 outlets | + Getting There & Trust card on SpaDetailScreen | + verified WhatsApp expansion & 340px @ 1.25x tests | `test/widget_test.dart` Round 5 group | S1, S2 |

## Invariants

- **INV-1 — Zero External Tracking & Verified Public Data:** Only verified public venue details; zero analytics or PII.
- **INV-2 — HTTPS & Safe Link Scheme:** `ExternalLinks` continues to allow only `https://` and `tel:`.

## Requirements

- **E05-REQ-01 (OKR-1) — Enriched Spa Schema & Verified Data:** `Spa.fromJson` shall parse optional `shuttleInfo`, `parkingInfo`, `nearbyPairings`, and `payPerVisit` with safe defaults, and `assets/data/jb_spas.json` shall include verified `whatsapp` (Family Thai Spa, SPA Manja) and transport/parking/pairing info for all 12 spas.
- **E05-REQ-02 (OKR-1) — Getting There & Trust UI:** `SpaDetailScreen` shall display a **Getting There & Trust** card (shuttle/parking, pay-per-visit badge, nearby JB pairings) cleanly at 340px @ 1.25x scale, and `SpaCard` shall surface shuttle availability when present.

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | Spa model schema + verified jb_spas.json enrichment | E05-REQ-01 | INV-1 | OKR-1 |
| **S2** | Getting There & Trust UI + SpaCard shuttle cue + tests | E05-REQ-02 | INV-1, INV-2 | OKR-1 |

## Done when

- `uv run _bmad/method/scripts/tickets.py --project-root . trace epic-round5-venue-trust-enrichment` reports `clean: true`.
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` pass cleanly.
- Committed, pushed to `main`, and tagged `v0.5.0`.
