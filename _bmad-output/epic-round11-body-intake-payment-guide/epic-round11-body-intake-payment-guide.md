---
type: epic
title: Round 11 - Body Intake Counter Card & JB Payment Readiness Guide
okrs: [OKR-1]
invariants: [INV-1, INV-2]
sources: [lib/screens/spa_detail_screen.dart, lib/screens/crossing_screen.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round10-holidays-camzoom-visited-indoor-a11y]
status: done
refined: true
risk: low
---

# Round 11 - Body Intake Counter Card & JB Payment Readiness Guide

## Description

Deliver **Body Focus & Avoid-Zone Counter Card (EN / 中文 / BM)** and **Cashless / DuitNow QR & Cash Readiness Badges + JB Payment & Tipping Guide** for **JB SPALAH** (`1.10.0+15` / `v0.11.0`), staying 100% offline-friendly (`INV-1`) and overflow-free at `340px @ 1.25x` text scale.

## OKRs

| ID | Measure | Baseline | Passable | Good | Excellent | How Measured | Owning Stories |
| --- | --- | --- | --- | --- | --- | --- | --- |
| OKR-1 | Counter communication & payment clarity | Basic pressure-only counter card, no payment readiness guide | Body focus/avoid zones in EN/ZH/BM | + Payment readiness badges on venue detail | + JB Payment & Tipping Guide on CrossingScreen, all tested at 340px @ 1.25x | `test/widget_test.dart` Round 11 group | S1, S2 |

## Invariants

- **INV-1 — Zero External Tracking & Local-Only State:** Counter card intake selections and payment guide are 100% offline with zero network calls or PII.
- **INV-2 — HTTPS & Safe Link Scheme:** No new external URLs introduced; existing `ExternalLinks` HTTPS rules preserved.

## Requirements

- **E11-REQ-01 (OKR-1) — Body Focus & Avoid-Zone Counter Card:** Upgrade the offline Show Receptionist / Counter Card on `SpaDetailScreen` with selectable Focus Areas (*Neck & Shoulders*, *Lower Back*, *Feet & Calves*) and Avoid / Oil preferences (*Gentle on Knees*, *No Oil / Dry*, *Warm Oil*) rendered in English, 中文, and Bahasa Melayu.
- **E11-REQ-02 (OKR-1) — Payment Readiness & Tipping Guide:** Surface payment readiness badges (**DuitNow / TNG QR**, **Card & Cash / Cash Preferred**, **RM 30–50 Cash**) on `SpaDetailScreen` and add an on-device **JB Payment & Tipping Guide** card on `CrossingScreen`.

## Story Coverage Matrix

| Story | Slice | Requirements | Invariants | OKRs |
| --- | --- | --- | --- | --- |
| **S1** | Body Focus & Avoid-Zone Counter Card (EN / ZH / BM) | E11-REQ-01 | INV-1 | OKR-1 |
| **S2** | Payment Readiness Badges & JB Payment/Tipping Guide | E11-REQ-02 | INV-1 | OKR-1 |

## Done when

- `uv run _bmad/method/scripts/tickets.py --project-root . trace epic-round11-body-intake-payment-guide` reports `clean: true`.
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, and `flutter test` pass cleanly (`41/41`).
- Committed, pushed to `main`, and tagged `v0.11.0`.
