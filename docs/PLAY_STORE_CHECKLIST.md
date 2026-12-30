# Google Play Store Checklist — JB SPALAH (OK Lah App Studio)

This checklist tracks what is already verified in the codebase and the remaining console/store steps before submitting to **Production** on Google Play.

## Already Verified in Code
- **Package ID & App Label:** `com.oklahappstudio.jbspalah` • **JB SPALAH** (`android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`)
- **Android API Compliance (2026+):** `compileSdk = 36`, `targetSdk = 36`, `minSdk = 24` (`FlutterExtension.kt`), targeting Android 16 (API level 36) required since August 31, 2026.
- **Privacy & Backup Hardening:** `android:allowBackup="false"`, strictly HTTPS endpoints (`api.data.gov.sg`, `api.frankfurter.dev`, `open.er-api.com`, OpenStreetMap tiles, Google Places API New), Android system Photo Picker (no invasive `READ_MEDIA_IMAGES` storage scan needed), zero user account creation, zero personal profile storage.
- **AdMob Ready & Release-Safe:** `google_mobile_ads` wired with ProGuard keep rules (`android/app/proguard-rules.pro`) to prevent R8 startup crashes; `SpaAdBanner` collapses cleanly in release mode when no live ad is loaded (no placeholder UI shown to reviewers).
- **In-App Disclosure & Privacy Policy:** Accessible inside the app (Explore header info button & footer) plus [docs/privacy-policy.html](privacy-policy.html) and [docs/app-ads.txt](app-ads.txt) template.
- **Verified Venue Directory:** Verified Johor Bahru spa venues with safe fallbacks (`Directions`, `Call`, `Website`, `WhatsApp`, `On Map`, `Add to Google Calendar`).
- **Live Currency Clarity:** Bidirectional `MYR ⇄ SGD` and `SGD ⇄ MYR` reference rates with timestamps and indicative-rate disclaimer.
- **2D Pixel Tiger Icons & Store Graphics:** Android adaptive/legacy `mipmap-*/ic_launcher*.png` icons, `docs/play-store/app_icon_512.png` (`512x512` PNG), and `docs/play-store/feature_graphic_1024x500.png` (`1024x500` RGB PNG without alpha) are generated and verified.

## Remaining Store & Signing Steps
1. **Live AdMob IDs & `app-ads.txt` (If Enabling Ads)**
   - Replace the sample `APPLICATION_ID` in `android/app/src/main/AndroidManifest.xml` with your real AdMob App ID, and pass `--dart-define=ADMOB_BANNER_ID=ca-app-pub-XXXX/YYYY`.
   - Host `docs/app-ads.txt` (with your `pub-XXXXXXXXXXXXXXXX` ID) at your developer website root.
   - If distributing in EEA/UK, enable a UMP consent prompt; otherwise target **Singapore, Malaysia & ASEAN** at launch.
2. **Phone Screenshots for Store Listing**
   - Capture 3–4 clean Android phone screenshots (Explore, Causeway & Tuas + MYR/SGD Converter, Map, Spa Detail) for your Play Store listing gallery.
3. **Upload Keystore & Signed `.aab` Bundle**
   - Generate an upload keystore (`keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`).
   - Add `android/key.properties` locally (from `android/key.properties.example`) or set GitHub Actions secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_PASSWORD`, `ANDROID_KEY_ALIAS`) so CI signs `app-release.aab` automatically.
   - Never commit `*.jks` or `key.properties` to Git.
4. **Play Console Forms & Privacy Policy URL**
   - Host `docs/privacy-policy.html` (e.g., GitHub Pages) and paste the public HTTPS URL into Play Console's **App content -> Privacy policy**.
   - Declare **Ads: Yes, my app contains ads** and **Advertising ID (`AD_ID`)** if using AdMob.
   - Complete **Data safety** (declare Google Mobile Ads SDK data: approximate location/IP, app interactions, diagnostics, and device/ad IDs; user-saved favorites/notes stay on-device only), **Content rating**, and **Target audience** (Adults 18+, not targeted at children).
5. **Closed Testing (New Personal Accounts)**
   - Upload the signed `.aab` to **Closed testing**, recruit **12+ testers** (15–16 recommended) to stay continuously opted in for **14 consecutive days**, then apply for **Production** access.
