# BMAD Rounds Log — JB SPALAH

| Round | Epic | Release | Commit | Tests | Highlights |
| --- | --- | --- | --- | --- | --- |
| 1 | `epic-cross-border-booking` | v0.3.0 | 9417ad9 | 24 | Route/budget/Open Late filters, crossing badges, 1–4 pax estimator, WhatsApp/copy inquiry |
| 2 | `epic-shortlist-planner` | v0.3.1 | 19cca04 | 25 | Shortlist budget range, sort chips, copy shortlist |
| 3 | `epic-ux-audit-touch-targets` | v0.3.2 | 2699a11 | 26 | Heart button 44dp touch target |
| 4 | `epic-round4-discovery-compare-a11y` | v0.4.0 | 56467bb | 29 | Access filter, Shortlist Compare, Grab/Bus trip cost, 44dp targets, Semantics, persisted sort |
| 5 | `epic-round5-venue-trust-enrichment` | v0.5.0 | 9360035 | 31 | Verified WhatsApp (4/12), shuttle/parking/pairings, Pay-per-visit trust card |
| 6 | `epic-round6-smart-booking-map-rts-notes` | v0.6.0 | 0660455 | 33 | CIQ/Tuas distance, Map pins, RTS 2027 preview, therapist/room prefs, last-start cutoff, private notes, EN/ZH/BM counter card |
| 7 | `epic-round7-admob-banner-preview` | v0.7.0 / v0.7.1 | 26e3809 | 34 | Google AdMob SDK + test App ID + Explore bottom banner with dummy preview + Privacy disclosure + R8 ProGuard startup fix |

## Lessons learned (reuse next round)
- Run tickets with `uv run _bmad/method/scripts/tickets.py --project-root . ...` (plain `python3` lacks PyYAML).
- Widget tests: use `loadedAssetSpas` from `setUpAll`; loading assets inside `testWidgets` hung the run for 5+ minutes. Wrap long runs in `timeout 240`.
- Add tests inside `main()`'s groups, not at file end (helper classes follow `main`).
- Dart strings: write `S\$` for a literal dollar before text; avoid extra backslashes.
- Never `pkill -f` with a pattern that matches your own command line.
- Always check 340px @ 1.25x text scale; use `Wrap`/`Flexible`.
- Start new epics from `_bmad-output/_templates/` and run `bash scripts/bmad_check.sh` to verify all epics trace `clean: true`.

## Backlog for next round
- Contrast re-check of muted text on `emeraldSoft`.
- Persist shortlist sort choice (on-device only).
- Mark stories `done` in tickets after user acceptance.
| 8 | `epic-round8-crossing-planner-split-calendar` | v0.8.0 | 45d4900 | 36 | Best Time to Cross, Border Checklist, pinned cam + default side, per-pax S$ split, Google Calendar reminder |
| 9 | `epic-round9-pre-submission-polish` | v0.9.0 | 84310a2 | 38 | Release AdGate, app-ads.txt & checklist sync, Share/Suggest buttons, 1-time Welcome sheet, compact banner fix |
| 10 | `epic-round10-holidays-camzoom-visited-indoor-a11y` | v0.10.0 | v0.10.0 | 40 | SG/Johor holidays jam alert, pinch-to-zoom camera viewer, Visited + 1-5 rating + Recently Viewed, Indoor/Mall filter, 44dp & Semantics audit |
| 11 | `epic-round11-body-intake-payment-guide` | v0.11.0 | v0.11.0 | 41 | Body Focus & Avoid-Zone Counter Card (EN/ZH/BM), DuitNow/Card/Cash readiness badges, JB Payment & Tipping Guide |
| 12 | `epic-round12-expand-directory-mood-unvisited` | v0.12.0 | v0.12.0 | 43 | 18 verified JB spas, Goal-Based Quick Match presets, New-to-Me unvisited filter, X/18 Explored progress pill |
