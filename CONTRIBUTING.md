# Contributing to JB Spa Guide

Thanks for contributing to **JB Spa Guide** (`app-spa-jb`)!

## Development Setup

1. Install **Flutter** (3.x stable) and the **Android SDK** (`flutter doctor`).
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app on an Android emulator or device:
   ```bash
   flutter run
   ```

## Before Opening a Pull Request

Run all three checks locally:

```bash
dart format lib test
flutter analyze
flutter test
```

## Adding or Updating Johor Bahru Spas

Starter listings live in `assets/data/jb_spas.json`. Each entry requires:

- `id`: unique slug (e.g., `"jb-13"`)
- `name`, `area`, `neighborhood`, `address`
- `latitude`, `longitude`: accurate Johor Bahru decimal coordinates
- `openTime`, `closeTime`: 24-hour `HH:mm` format (supports past-midnight closing such as `"02:00"`)
- `category`, `priceTier` (`$`, `$$`, `$$$`), `minPriceRm`, `maxPriceRm`
- `highlights`, `description`, `phone`, `whatsapp`, `accentHex`
- `services`: non-empty list of `{ name, durationMinutes, priceRm, description }`
