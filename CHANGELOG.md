# Changelog

All notable changes to **JB SPALAH** (`app-spa-jb`) will be documented in this file.

## [0.1.0] - 2026-12-28

### Added
- Flutter Android app scaffold (`com.oklahappstudio.jbspalah` by **OK Lah App Studio**) with Material 3 botanical wellness theme.
- Starter dataset of 12 Johor Bahru spas across 7 districts in `assets/data/jb_spas.json`.
- **Explore** directory with search, Johor Bahru area chips, treatment style filter, Open Now toggle, and sort options.
- **Map** view powered by `flutter_map` and OpenStreetMap with JB district quick-jump pills, price pin markers, and a synchronized bottom preview carousel.
- **Saved** favorites tab backed by `shared_preferences` with undoable removal.
- **Spa Detail** screen with quick actions (`Directions`, `Call`, `WhatsApp`, `On Map`) and an interactive MYR treatment visit estimator.
- GitHub Actions Android CI workflow, issue/PR templates, editor config, and Play Store release signing template (`android/key.properties.example`).
