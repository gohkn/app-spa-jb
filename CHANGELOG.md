# Changelog

All notable changes to **JB SPALAH** (`app-spa-jb`) will be documented in this file.

## [0.12.0] - 2026-12-31

### Added & Improved
- **BMAD Round 12 (`epic-round12-expand-directory-mood-unvisited`)**:
  - **Expanded Curated Directory (`12` → `18` Venues)**: Added 6 verified Johor Bahru spas (`jb-13`–`jb-18` across Paradigm Mall, Mid Valley Southkey, Komtar JBCC, Austin Heights, KSL City Mall, and Puteri Harbour) in `assets/data/jb_spas.json`.
  - **Goal-Based Quick Match (`ExploreScreen`, `SpaDirectoryController`)**: Added 1-tap **What do you need today?** presets (*Deep Muscle*, *Foot Reflexology*, *Couples Suite*, *Late Night*, *Rainy-Day Mall*).
  - **New to Me Filter & Exploration Progress (`ExploreScreen`, `SpaDirectoryController`)**: Added `unvisitedOnly` (**New to Me**) filter chip and **`X/18 Explored`** progress pill in the Explore results header.
  - **Tests**: Updated dataset assertions and added Round 12 unit/widget tests at 340px @ 1.25x text scale (43 tests total).

## [0.11.0] - 2026-12-30

### Added & Improved
- **BMAD Round 11 (`epic-round11-body-intake-payment-guide`)**:
  - **Body Focus & Avoid-Zone Counter Card (`SpaDetailScreen`)**: Upgraded the offline **Show Receptionist (EN / 中文 / BM)** sheet with selectable Focus Areas (*Neck & Shoulders*, *Lower Back*, *Feet & Calves*) and Avoid / Oil preferences (*Gentle on Knees*, *No Oil / Dry*, *Warm Oil*) translated into English, 中文, and Bahasa Melayu.
  - **Payment Readiness & Tipping Guide (`SpaDetailScreen`, `CrossingScreen`)**: Added **DuitNow / TNG QR**, **Card & Cash / Cash Preferred**, and **RM 30–50 Cash** readiness badges in `Getting There & Trust`, plus an offline **JB Payment & Tipping Guide** card on `CrossingScreen`.
  - **Tests**: Added Round 11 widget test verifying payment readiness badges, Counter Card focus/avoid translations, and CrossingScreen payment guide at 340px @ 1.25x text scale (41 tests total).

## [0.10.0] - 2026-12-30

### Added & Improved
- **BMAD Round 10 (`epic-round10-holidays-camzoom-visited-indoor-a11y`)**:
  - **SG & Johor Public Holidays Jam Alert (`CrossingScreen`)**: Added `SgJbHolidayCalendar` (`lib/data/sg_jb_holidays.dart`) surfacing upcoming Singapore & Johor state public holidays with `High Jam Soon` / `Long Weekend` badges.
  - **Pinch-to-Zoom Traffic Camera Viewer (`CrossingScreen`)**: Tapping any live Woodlands/Tuas camera image opens a full-screen `InteractiveViewer` modal (`1.0x–4.0x` zoom).
  - **Visited Stamp, 1–5★ Personal Rating & Recently Viewed (`SpaDirectoryController`, `SpaDetailScreen`, `SpaCard`, `ExploreScreen`)**: Persisted on-device visit log, personal star rating, and up to 6 recently viewed spas.
  - **Indoor / Mall Rainy-Day Filter (`ExploreScreen`, `Spa`)**: Added `Spa.isIndoorOrMall` and `Indoor / Mall` filter chip.
  - **44dp Touch Targets & Semantics Audit**: Replaced `visualDensity.compact` on `SpaDetailScreen` chips with padded tap targets, enforced 44dp min size on `_MapControlButton`, and added `Semantics` labels on `CrossingScreen` and `AppInfoSheet` (40 tests total).

## [0.9.0] - 2026-12-30

### Added & Improved
- **BMAD Round 9 (`epic-round9-pre-submission-polish`)**:
  - **Release Ad Gate & Store Assets**: `SpaAdBanner` collapses (`SizedBox.shrink()`) in `kReleaseMode` when no live ad is loaded; added `docs/app-ads.txt` template and synced `docs/PLAY_STORE_CHECKLIST.md` for AdMob, `AD_ID`, Data Safety, and 2D pixel tiger icons.
  - **Share & Suggest in `AppInfoSheet`**: Added 44dp **Share App** and **Report / Suggest** buttons to `AppInfoSheet`.
  - **First-Launch Welcome Sheet**: Added 1-time scrollable **Welcome to JB SPALAH!** sheet persisted on-device via `SpaDirectoryController.hasSeenWelcome` / `markWelcomeSeen()`.
  - **Compact Banner Overflow Fix & Tests**: Fixed `SpaArtworkBanner` compact height (`<= 110`) text-scale overflow and added 2 Round 9 tests (38 tests total).

## [0.8.0] - 2026-12-30

### Added & Improved
- **BMAD Round 8 (`epic-round8-crossing-planner-split-calendar`)**:
  - **Crossing Planner & Pinned Cams (`CrossingScreen`)**: Added **Best Time to Cross** peak-hour guide, interactive on-device **Pre-Trip Border Checklist** (MyICA QR, Passport, VEP/Autopass, Touch 'n Go), persisted default crossing side, and 44dp **Pin camera** buttons on camera cards (`CrossingStatusController`).
  - **Per-Person `S$` Split & Calendar Reminder (`SpaDetailScreen`)**: Sticky estimator bar now shows `RM/pax • S$/pax` split for 2–4 guests, and added **Add to Google Calendar** (`ExternalLinks.buildCalendarUrl` via HTTPS).
  - **Tests**: 2 new unit/widget tests verifying persistence, HTTPS calendar URL, and 340px @ 1.25x layout (36 tests total).

## [0.7.2] - 2026-12-30

### Changed
- Updated all app icons (`mipmap-*/ic_launcher*.png`, `ic_launcher_background.xml`, `web/icons/*`, `assets/images/jb_spalah_logo.png`) and Play Store graphics (`docs/play-store/app_icon_512.png`, `docs/play-store/feature_graphic_1024x500.png`) to the new **2D Pixel Tiger Spa + `JB SPALAH`** mascot icon.

## [0.7.1] - 2026-12-30

### Fixed
- Added `android/app/proguard-rules.pro` (keeping `androidx.work.impl.WorkDatabase_Impl` and `androidx.room.RoomDatabase` subclasses) and wired it into `android/app/build.gradle.kts` to fix the `google_mobile_ads` R8 release-mode startup crash.

## [0.7.0] - 2026-12-30

### Added & Improved
- **BMAD Round 7 (`epic-round7-admob-banner-preview`)**:
  - **Google AdMob Banner & Dummy Preview**: Added `google_mobile_ads` with Google's official sample App ID in `AndroidManifest.xml`, safe `SpaAdMobService.initialize()` in `main.dart`, and `SpaAdBanner` (`lib/widgets/spa_ad_banner.dart`) pinned at the bottom of `ExploreScreen` (renders live Google Test Ad on mobile when loaded and a realistic `Ad Preview • 320×50 Banner Slot` card otherwise).
  - **Privacy Disclosures**: Updated `AppInfoSheet` and `docs/privacy-policy.html` to disclose Google AdMob / Advertising ID usage.
  - **Tests**: Added Round 7 `SpaAdBanner` dummy preview test at 340px @ 1.25x scale (34 tests total).

## [0.6.0] - 2026-12-30

### Added & Improved
- **BMAD Round 6 (`epic-round6-smart-booking-map-rts-notes`)**:
  - **Checkpoint Distance & Map Landmarks**: Computed straight-line `km` from JB Sentral CIQ / Tuas 2nd Link (`Spa.distanceKmFromCheckpoint`, `checkpointDistanceLabel`), surfaced on `SpaCard` and `MapScreen`, plus landmark pins for **JB CIQ**, **RTS 2027**, and **Tuas CIQ** on `MapScreen`.
  - **RTS Link (Feb 2027) Preview**: Added Woodlands North ↔ Bukit Chagar RTS preview card (`~5 min • S$9 / RM 9`) with a shortcut to Causeway/CIQ spas on `CrossingScreen`.
  - **Smart Inquiry & Last-Start Cutoff**: Added Therapist (`Any`, `Female`, `Male`) and Room (`Standard`, `Private / Lockable`) preferences in `ExternalLinks.buildInquiryMessage` & `SpaDetailScreen`, plus `Spa.fitsBeforeClose` cutoff warning.
  - **On-Device Private Notes**: Added per-spa private note editor persisted locally in `SharedPreferences` (`SpaDirectoryController.setSpaNote`).
  - **Offline Show Receptionist Card**: Added EN / 中文 / BM counter card sheet with Light / Medium / Firm pressure toggle on `SpaDetailScreen`.
  - **Tests**: 2 new unit/widget tests including 340px @ 1.25x narrow-viewport checks (33 tests total).

## [0.5.0] - 2026-12-30

### Added & Improved
- **BMAD Round 5 (`epic-round5-venue-trust-enrichment`)**:
  - **Enriched `Spa` Schema & Data**: Added `shuttleInfo`, `parkingInfo`, `nearbyPairings`, and `payPerVisit` to `Spa` and populated all 12 venues in `assets/data/jb_spas.json`, plus verified `whatsapp` booking numbers for Family Thai Spa (`+6018-989 3569`) and SPA Manja (`+6011-3311 1080`) and complimentary 2-way shuttle info for Bangkok Spa Taman Pelangi.
  - **Getting There & Trust UI**: Added a **Getting There & Trust** card on `SpaDetailScreen` (Pay-per-visit badge, shuttle/parking details, nearby JB day-trip pairings) and a **Free Shuttle** pill on `SpaCard`.
  - **Tests**: 2 new unit/widget tests verifying enriched data and 340px @ 1.25x rendering (31 tests total).

## [0.4.0] - 2026-12-30

### Added & Improved
- **BMAD Round 4 (`epic-round4-discovery-compare-a11y`)**:
  - **Access & Vibe Filter (Explore)**: Filter spas by `Walkable CIQ`, `Mall / Parking`, or `Couples Suite` (`SpaAccessFilter`).
  - **Side-by-Side Shortlist Compare (`Saved Spas`)**: Compare up to 3 shortlisted spas on entry price (`RM` + `S$`), crossing route, hours, couples suite, and access.
  - **All-In Trip Cost Toggle (`SpaDetailScreen`)**: Optional `+RM 15` / `+RM 30 Grab/Bus` ride add-on reflected in the estimator bar (`RM` + `S$`).
  - **Accessibility & Persistence**: Persisted shortlist sort order in `SharedPreferences`, 44dp minimum touch targets on compact icon buttons (`SpaDetailScreen` & `MapScreen`), `Semantics` labels on `CrossingScreen` & `AppInfoSheet`, and improved `emeraldSoft` text contrast.
  - **Tests**: 3 new unit/widget tests including 340px @ 1.25x narrow-viewport checks (29 tests total).

## [0.3.2] - 2026-12-29

### Improved
- BMAD Round 3 (UX audit): spa card favourite (heart) button enlarged to a 44dp touch target, with a regression test (26 tests total).

## [0.3.1] - 2026-12-29

### Added
- BMAD Round 2: Saved Spas shortlist planner with entry-price range (RM and approx. S$), sort chips (Saved order / Cheapest / By area) and a copy-shortlist button.
- New `lib/utils/shortlist.dart` helpers and a unit test (25 tests total).

## [0.3.0] - 2026-12-29

### Added
- Adopted **BMad Method v7** (`_bmad/`, `_bmad-output/`, `.agents/skills/`, `AGENTS.md`, `docs/DESIGN.md`); first round delivered as epic `epic-cross-border-booking`.
- Explore filters: Causeway/Tuas route, budget cap (RM150/RM220) and Open Late chips.
- "Via Causeway"/"Via Tuas" badges on spa cards and a "Browse spas" shortcut from the Crossing tab.
- 1–4 pax estimator with timing chips, RM + S$ totals, and pre-filled WhatsApp / copy-to-clipboard inquiry.
- 5 new widget tests (24 total) and narrow-screen overflow fixes.

## [0.2.0] - 2026-12-29

### Added & Improved
- Added the **Cute Tiger Spa** mascot identity across Android adaptive and legacy launcher icons (`mipmap-*/ic_launcher*.png`), PWA web icons, in-app Explore hero and Info sheet branding, and Play Store graphics (`docs/play-store/app_icon_512.png`, `docs/play-store/feature_graphic_1024x500.png`).
- Upgraded theme colors to an uplifting sunlit tropical jade, mango gold, and coral-peach palette (`AppColors`) with WCAG-verified contrast and adaptive spacing for large accessibility font sizes.
- Live bidirectional **MYR ↔ SGD & SGD ↔ MYR** exchange-rate fetcher (`api.frankfurter.dev` with `open.er-api.com` fallback and `SharedPreferences` cache) plus interactive converter sheet, Crossing tab integration, dual-currency card prices, and tappable detail visit estimator.
- Replaced synthetic `555` placeholder phone entries in `assets/data/jb_spas.json` with 12 verified Johor Bahru spa venues across all 7 districts and added official `websiteUrl` / smart `inquireOrContact` fallbacks.
- Play Store readiness hardening: in-app **Privacy & Data Info** sheet, hosted-ready `docs/privacy-policy.html`, `docs/PLAY_STORE_CHECKLIST.md`, `android:usesCleartextTraffic="false"`, and GitHub Actions `.aab` App Bundle build + optional keystore signing support.

## [0.1.0] - 2026-12-28

### Added
- Flutter Android app scaffold (`com.oklahappstudio.jbspalah` by **OK Lah App Studio**) with Material 3 botanical wellness theme.
- Starter dataset of 12 Johor Bahru spas across 7 districts in `assets/data/jb_spas.json`.
- **Explore** directory with search, Johor Bahru area chips, treatment style filter, Open Now toggle, and sort options.
- **Map** view powered by `flutter_map` and OpenStreetMap with JB district quick-jump pills, price pin markers, and a synchronized bottom preview carousel.
- **Saved** favorites tab backed by `shared_preferences` with undoable removal.
- **Spa Detail** screen with quick actions (`Directions`, `Call`, `WhatsApp`, `On Map`) and an interactive MYR treatment visit estimator.
- GitHub Actions Android CI workflow, issue/PR templates, editor config, and Play Store release signing template (`android/key.properties.example`).
