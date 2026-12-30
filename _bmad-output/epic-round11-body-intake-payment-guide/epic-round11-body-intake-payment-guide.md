---
type: epic
title: Round 11 - Body Intake Counter Card & JB Payment Readiness Guide
okrs: [OKR-1]
invariants: [INV-1, INV-2]
sources: [lib/screens/spa_detail_screen.dart, lib/screens/crossing_screen.dart]
companions: [docs/DESIGN.md, AGENTS.md]
after: [epic-round10-holidays-camzoom-visited-indoor-a11y]
status: in-progress
refined: true
risk: low
---

# Round 11 - Body Intake Counter Card & JB Payment Readiness Guide

## Goal
Deliver **Body Focus & Avoid-Zone Counter Card (EN / 中文 / BM)** and **Cashless / DuitNow QR & Cash Readiness Badges + JB Payment & Tipping Guide** for **JB SPALAH** (`1.10.0+15` / `v0.11.0`), staying 100% offline-friendly (`INV-1`) and overflow-free at 340px @ 1.25x text scale.

## Requirements
- **E11-REQ-01**: Upgrade the offline Show Receptionist / Counter Card on `SpaDetailScreen` with selectable Focus Areas (*Neck & Shoulders*, *Lower Back*, *Feet & Calves*) and Avoid / Oil preferences (*Avoid Knees / Injury*, *Warm Oil / No Oil*) rendered in English, 中文, and Bahasa Melayu.
- **E11-REQ-02**: Surface payment readiness badges (**DuitNow / TNG QR**, **Card**, **MYR Cash Buffer**) on `SpaDetailScreen` and add an on-device **JB Payment & Tipping Guide** card on `CrossingScreen`.
