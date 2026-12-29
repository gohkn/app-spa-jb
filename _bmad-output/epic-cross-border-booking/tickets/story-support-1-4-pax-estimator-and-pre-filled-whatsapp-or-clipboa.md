---
id: 3
type: story
title: "Support 1-4 pax estimator and pre-filled WhatsApp or clipboard inquiry"
parent: epic-cross-border-booking
covers: [E01-REQ-04, E01-REQ-05, E01-REQ-06]
okrs: [OKR-2]
invariants: [INV-1, INV-2]
context: [docs/DESIGN.md, AGENTS.md]
after: [2]
refined: true
hitl: false
risk: low
---

# Support 1-4 pax estimator and pre-filled WhatsApp or clipboard inquiry

## Description

**What changes:** Upgrade `SpaDetailScreen` and `ExternalLinks` from single-person treatment calculation to a 1–4 guest visit planner with session timing and rich inquiry message composition.

**Planner & inquiry flow:**
- Treatment Menu lets users choose `1–4 guests` (`pax`) and preferred timing (`Flexible`, `Today`, `Evening`, `Weekend`), multiplying total `RM` and live `≈ S$` cleanly.
- `ExternalLinks.buildInquiryMessage` formats spa name, treatments, pax, timing, and MYR/SGD estimate into WhatsApp `wa.me` links and provides one-tap clipboard copying for any outlet.

## Requirements

- **E01-REQ-04 — Multi-Pax Estimator & Timing Selection:** WHEN a user selects treatments and changes guest count (`1`–`4`) or preferred timing in `SpaDetailScreen`, the sticky bottom estimator bar shall display per-guest and total `RM` and live converted `S$` (`perGuestRm * pax`).
- **E01-REQ-05 (OKR-2) — Pre-Filled Inquiry Builder & Clipboard Fallback:** WHEN the user taps `Inquire` or `Copy` in the sticky estimator bar, `ExternalLinks.buildInquiryMessage` shall include spa name, services, guest count (`pax`), optional timing, and `RM` / `≈ S$` total; IF the spa has no WhatsApp number, THEN users can copy the same inquiry text to clipboard alongside opening the venue website or dialer.
- **E01-REQ-06 — Automated Verification Coverage:** WHEN `flutter test` executes, unit and widget tests shall verify `Spa.isOpenLate`, controller route/budget/late filtering, `CrossingScreen` route handoff, `1–4 pax` estimator calculation, and `buildInquiryMessage` / clipboard fallback.

## Invariants & Boundaries

- Binding invariants: `INV-1` (no user identity or PII persisted/transmitted by the app), `INV-2` (`wa.me` stays strict HTTPS via `ExternalLinks`).
- Must not change: Custom gallery/HTTPS photo editing on `SpaDetailScreen` or `tel:` / `https:` launch validation.

## Verification

| Case / ID | Input / Condition | Expected Observable Output | Check Method |
| --- | --- | --- | --- |
| E01-REQ-04 | Select RM 128 service, tap `2 pax`, `Evening` | Sticky bar shows `Est. RM 256`, live `≈ S$`, and `2 guests • Evening` | Widget test on `SpaDetailScreen` |
| E01-REQ-05 | Build inquiry + tap `Copy` on non-WhatsApp venue | Formatted message matches services/pax/estimate and copies to clipboard | Unit & widget test |
| E01-REQ-06 | Run `bash scripts/setup.sh --verify` | Zero analyzer warnings and all tests pass | Local CI verification script |

Verify: Open any spa detail screen, pick a treatment, switch to 2 pax + Evening, confirm MYR and S$ totals double cleanly, tap Copy, and run flutter test.

## References

- parent — _bmad-output/epic-cross-border-booking/epic-cross-border-booking.md, section Requirements
- design — docs/DESIGN.md, section Components
- agent-context — AGENTS.md, section Running and verifying
