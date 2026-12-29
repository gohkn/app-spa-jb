---
name: JB SPALAH Design System
description: Sunlit tropical wellness visual system for Johor Bahru spa, onsen, and cross-border Singapore day-tripper discovery (OK Lah App Studio).
colors:
  emerald: '#0B7A68'
  emerald-bright: '#149E87'
  emerald-dark: '#095D50'
  emerald-soft: '#E2F7F1'
  sage-mist: '#F0FAF7'
  terracotta: '#D96B43'
  terracotta-ink: '#9F421F'
  terracotta-soft: '#FFF0E5'
  gold-warm: '#F5A623'
  mascot-teal: '#139D84'
  linen: '#FFFBF2'
  surface-card: '#FFFFFF'
  border: '#EADFD0'
  ink: '#1A2622'
  muted: '#53635C'
  open-green: '#126E3C'
  open-green-soft: '#E1F7EA'
  closed-slate: '#5E6863'
  closed-slate-soft: '#EEF1EF'
  star-amber: '#E59A00'
  heart-rose: '#E63962'
typography:
  display:
    note: 'Android Material 3 Title/Headline scaled 22–26px, Weight 800'
  title:
    fontSize: 17px
    fontWeight: 800
    lineHeight: 1.25
  body:
    fontSize: 14px
    fontWeight: 500
    lineHeight: 1.42
  caption:
    fontSize: 11.5px
    fontWeight: 600
rounded:
  sm: 12px
  md: 18px
  lg: 22px
  xl: 24px
  full: 9999px
spacing:
  xs: 6px
  sm: 10px
  md: 14px
  lg: 16px
  xl: 20px
components:
  spa-card:
    background: '{colors.surface-card}'
    borderColor: '{colors.border}'
    radius: '{rounded.lg}'
  primary-action:
    background: '{colors.emerald}'
    foreground: '{colors.surface-card}'
    radius: '{rounded.sm}'
  warm-pill:
    background: '{colors.terracotta-soft}'
    foreground: '{colors.terracotta-ink}'
    radius: '{rounded.full}'
  cool-pill:
    background: '{colors.emerald-soft}'
    foreground: '{colors.emerald}'
    radius: '{rounded.full}'
---

# JB SPALAH Design System

## Brand & Style

Sunlit tropical wellness — breezy, welcoming, and calm rather than clinical or dark-luxury. **OK Lah App Studio** anchors JB SPALAH with a warm ivory backdrop (`{colors.linen}`), vivid botanical teal (`{colors.emerald}`), coral-terracotta accents (`{colors.terracotta}`), and the friendly Tiger-in-Onsen mascot (`{colors.mascot-teal}`). Every surface favors instant scannability for Malaysians and Singaporeans planning quick Johor Bahru spa visits.

## Colors

- **`{colors.emerald}` / `{colors.emerald-dark}` / `{colors.emerald-bright}`**: Primary actions, navigation selection, MYR prices, and gradient hero headers.
- **`{colors.terracotta}` / `{colors.terracotta-ink}`**: Featured ribbons, warm tags (`Couples`, `Onsen`, `Late`), and accessible dark coral text (`{colors.terracotta-ink}` achieves WCAG AA `>= 4.5:1` on `{colors.terracotta-soft}`).
- **`{colors.linen}` / `{colors.surface-card}`**: Warm cream canvas framing pure white elevated cards with crisp `{colors.border}` strokes (`1px`, no muddy drop shadows).
- **Status semantics**: Open outlets use `{colors.open-green}` on `{colors.open-green-soft}`; closed outlets use `{colors.closed-slate}` on `{colors.closed-slate-soft}`. Never rely on color hue alone — pair dots with text labels (`Open`, `Closed`).

## Typography

Inherits native Android Roboto / Material 3 scales defined in `AppTheme.build()` (`lib/theme/app_theme.dart`). High-frequency prices (`From RM ...`) and dual currency readouts (`≈ S$ ...`) use Weight 700–800 with compact tabular readability. Layouts must hold without horizontal overflow at narrow widths (`340px`) and `1.25x` accessibility font scale.

## Layout & Spacing

Explore uses single-column cards below `720px` width and responsive two-column grid cards at `>= 720px`. Standard outer screen gutter is `{spacing.lg}` (`16px`); card interior padding is `{spacing.md}`–`{spacing.lg}`. Horizontal filter bars must support scroll or `Wrap` cleanly so long category names, exchange rates, and checkpoint badges never clip.

## Elevation & Depth

Cards use `elevation: 0` with explicit `{colors.border}` hairline borders (`1px`) against `{colors.linen}` rather than heavy blurs. Interactive sticky bottom bars add a clean top `{colors.border}` divider.

## Shapes

Cards use `{rounded.lg}` (`22px`), hero banners and bottom sheets use `{rounded.xl}` (`24px`), inner controls use `{rounded.sm}` (`12px`), and filter chips / status badges use `{rounded.full}` (`9999px`).

## Components

- **`SpaCard` (`lib/widgets/spa_card.dart`)**: Artwork/photo banner (`142px`), title + open status pill, hours + crossing route badge, highlights (`Wrap` max 3), hairline divider, dual currency (`MYR` + `≈ S$`), and responsive `Wrap` footer (`Map` + `Details`).
- **Detail Visit Estimator (`lib/screens/spa_detail_screen.dart`)**: Multi-select treatment rows + guest pax selector + optional session window + sticky bottom summary (`Est. RM ...`, `≈ S$ ...`, `Inquire` CTA).

## Do's and Don'ts

- **Do** use `{colors.terracotta-ink}` (never `{colors.terracotta}`) for small text on `{colors.terracotta-soft}` backgrounds to maintain contrast.
- **Do** wrap footer action rows and tag bars with `Wrap` or `Expanded` + `TextOverflow.ellipsis` so `1.25x` font scaling stays overflow-free.
- **Don't** hardcode raw color hexes inside screens or widgets — add or reference tokens in `lib/theme/app_theme.dart` (`AppColors`).
- **Don't** replace explicit text labels (`Open`, `Via Causeway`, `Via Tuas`) with color-only dots.
