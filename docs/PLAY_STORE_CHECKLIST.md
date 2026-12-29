# Google Play Store Checklist — JB SPALAH (OK Lah App Studio)

This checklist tracks what is already verified in the codebase and the remaining console/store steps before submitting to **Production** on Google Play.

## Already Verified in Code
- **Package ID & App Label:** `com.oklahappstudio.jbspalah` • **JB SPALAH** (`android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`)
- **Android API Compliance (2026+):** `compileSdk = 36`, `targetSdk = 36`, `minSdk = 24` (`FlutterExtension.kt`), targeting Android 16 (API level 36) required since August 31, 2026.
- **Privacy & Backup Hardening:** `android:allowBackup="false"`, strictly HTTPS endpoints (`api.data.gov.sg`, `api.frankfurter.dev`, `open.er-api.com`, OpenStreetMap tiles, Google Places API New), Android system Photo Picker (no invasive `READ_MEDIA_IMAGES` storage scan needed), zero account creation, zero ad SDKs, zero analytics tracking.
- **In-App Disclosure & Privacy Policy:** Accessible inside the app (Explore header info button & footer) plus [docs/privacy-policy.html](privacy-policy.html).
- **Verified Venue Directory:** Replaced synthetic sample data with verified Johor Bahru spa venues and safe fallbacks (`Directions`, `Call`, `Website`, `WhatsApp`, `On Map`).
- **Live Currency Clarity:** Bidirectional `MYR ⇄ SGD` and `SGD ⇄ MYR` reference rates with timestamps and indicative-rate disclaimer.

- **Cute Tiger Mascot Icons & Store Graphics:** Android adaptive/legacy `mipmap-*/ic_launcher*.png` icons, `docs/play-store/app_icon_512.png` (`512x512` PNG), and `docs/play-store/feature_graphic_1024x500.png` (`1024x500` RGB PNG without alpha) are already generated and verified.

## Remaining Store & Signing Steps
1. **Phone Screenshots for Store Listing**
   - Capture at least 2–4 clean Android phone screenshots (Explore, Causeway & Tuas + MYR/SGD Converter, Map, Spa Detail) for your Play Store listing gallery.
2. **Upload Keystore & Signed `.aab` Bundle**
   - Generate an upload keystore (`keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`).
   - Add `android/key.properties` locally (from `android/key.properties.example`) or set GitHub Actions secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`) so CI signs `app-release.aab` automatically.
   - Never commit `*.jks` or `key.properties` to Git.
3. **Play Console Forms & Privacy Policy URL**
   - Enable GitHub Pages (on `/docs` or root) or host `docs/privacy-policy.html`, and paste the public HTTPS URL into Play Console's **App content -> Privacy policy** section.
   - Complete **Data safety** (no data collected or shared with third parties; local device storage + user-initiated HTTPS lookups), **Content rating** (All Ages / Teen wellness directory), and **Target audience** (Adults 18+, not targeted at children).
4. **Closed Testing (New Personal Accounts)**
   - Upload the signed `.aab` to **Closed testing**, recruit **12+ testers** (15–16 recommended) to stay continuously opted in for **14 consecutive days**, then apply for **Production** access.
