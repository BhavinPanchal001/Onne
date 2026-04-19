# Onne App — Package Name Change Checklist

> **Background**: The old Google Play Store developer account is no longer accessible.
> A new Play Store account is being created, which requires a new package name / app identifier
> since Google Play does not allow the same package name from a different account.

> **Current Package Name (Android)**: `com.onne.ai`
> **Current Bundle ID (iOS)**: `com.onne.ai`
> **New Package Name**: `TBD` _(fill in once decided)_

---

## 📌 What All Needs to Change? (High-Level Summary)

Changing the app identifier is **not just a one-line change**. It cascades into the following areas:

| # | What Needs to Change | Why |
|---|----------------------|-----|
| 1 | **New app listing on Google Play Store** | New developer account cannot reuse the old package name, so a brand new app listing is required |
| 2 | **New app listing on Apple App Store** | New bundle ID = new app in App Store Connect (even on the same Apple developer account) |
| 3 | **New in-app purchase / subscription products on BOTH stores** | Subscriptions are tied to the app listing. New app = must create subscriptions from scratch on both Google Play and App Store |
| 4 | **New Apple Shared Secret** | Required for iOS in-app purchase receipt verification. New app in App Store Connect = new shared secret |
| 5 | **New Google Cloud Service Account** | Required for Android subscription verification via Google Play Developer API. New Play Console account = new API access setup |
| 6 | **New Firebase app entries + config files** | Firebase config files (`google-services.json`, `GoogleService-Info.plist`) contain the package/bundle ID. New IDs = new app entries in Firebase + new config files |
| 7 | **FCM Push Notification setup** | Firebase Cloud Messaging must be configured for the new app entries (Android auto-works with new config file; iOS needs APNs key/certificate linked to new bundle ID) |
| 8 | **Code updates in ~10+ files** | Package name / bundle ID is hardcoded in Android config files, iOS project settings, Firebase options, in-app purchase verification logic, share URLs, and Dart imports |
| 9 | **New app signing setup** | Android needs keystore configuration for the new app; iOS needs new provisioning profiles for the new bundle ID |

> **Estimated effort**: 2–4 days (code changes take ~half a day; most time is spent on console setup, store verification, and testing IAP flows)

---

## PHASE 1: Google Play Store (New Account)

### 1.1 New Google Play Developer Account
- [ ] Register a new Google Play Developer account ($25 one-time fee)
- [ ] Complete identity verification (can take 2–7 days)

### 1.2 New App Listing on Google Play
- [ ] Create a new app listing in Google Play Console with the new package name
- [ ] Fill in store listing (description, screenshots, icons, etc.)
- [ ] Set up content rating questionnaire
- [ ] Set up pricing & distribution

### 1.3 In-App Purchase / Subscription Setup (Google Play)
- [ ] Go to **Monetize → Products → Subscriptions**
- [ ] Create a new subscription product (e.g., same monthly plan as before)
- [ ] Set pricing, billing period, free trial to match old configuration
- [ ] Note down the new **product ID** — this must be updated in the code (`lib/utils/global.dart` line 72)

### 1.4 Google Cloud Service Account (for Android Subscription Verification)
- [ ] In Google Cloud Console, create or link a **Service Account** to the new Play Console account
- [ ] Grant the service account **"Financial Data"** and **"View app information"** permissions in Play Console → **Settings → API Access**
- [ ] Download the new service account JSON key file
- [ ] Replace `assets/credentials/firebase-service-account.json` in the project with this new file

### 1.5 App Signing
- [ ] Generate a new upload keystore (or reuse existing one — either works since it's a new app listing)
- [ ] Update `android/keystore.properties` if keystore details changed

---

## PHASE 2: Apple App Store (Same Developer Account)

### 2.1 Register New Bundle ID
- [ ] Go to **Apple Developer Portal** → **Certificates, Identifiers & Profiles**
- [ ] Go to **Identifiers** → Click **"+"**
- [ ] Register a new **App ID** with the new bundle identifier (e.g., `com.newname.app`)
- [ ] Enable the following capabilities for this new App ID:
  - [ ] **Push Notifications**
  - [ ] **In-App Purchase** (enabled by default)
  - [ ] **Associated Domains** (if using deep links / universal links)

### 2.2 Create New App in App Store Connect
- [ ] Go to **App Store Connect** → **My Apps** → Click **"+"** → **New App**
- [ ] Select the new Bundle ID created above
- [ ] Fill in app name, primary language, SKU, etc.

### 2.3 In-App Purchase / Subscription Setup (App Store)
- [ ] In the new app → go to **In-App Purchases** section
- [ ] Create a new **Subscription Group** (e.g., "Premium")
- [ ] Create a new **Auto-Renewable Subscription** inside that group
- [ ] Set pricing to match old subscription ($2.99/month or as applicable)
- [ ] Submit subscription for review (required before going live)

### 2.4 App-Specific Shared Secret (for iOS Receipt Verification)
- [ ] In App Store Connect → new app → **In-App Purchases** → **App-Specific Shared Secret**
- [ ] Click **Generate** to get a new shared secret
- [ ] Update the value in code: `lib/utils/global.dart` line 866 (`appleSecret`)
- [ ] _(Alternative: If you're using a **Master Shared Secret** from the same Apple account, it may still work — verify before regenerating)_

### 2.5 Push Notifications (APNs for FCM)
- [ ] **If using APNs Auth Key (.p8)** — No change needed (p8 keys are team-wide, not app-specific) ✅
- [ ] **If using APNs Certificate (.p12)** — Generate a new APNs certificate for the new Bundle ID in Apple Developer Portal
- [ ] Upload the APNs key/certificate to Firebase Console → Project Settings → Cloud Messaging → iOS

### 2.6 Provisioning Profiles
- [ ] Create new **Development** provisioning profile for the new Bundle ID
- [ ] Create new **Distribution** provisioning profile for the new Bundle ID
- [ ] Download and install on build machines / CI

---

## PHASE 3: Firebase Configuration

### 3.1 Add New Apps to Firebase Project
> Recommended: Reuse the existing Firebase project (`onni-6448a`) — just add new app entries.

- [ ] Go to **Firebase Console** → Project `onni-6448a` → **Project Settings**

#### Android:
- [ ] Click **"Add App"** → Select **Android**
- [ ] Enter the new package name
- [ ] Download the new `google-services.json`
- [ ] Place it in `android/app/google-services.json` (replace old file)

#### iOS:
- [ ] Click **"Add App"** → Select **iOS**
- [ ] Enter the new Bundle ID
- [ ] Download the new `GoogleService-Info.plist`
- [ ] Place it in `ios/Runner/GoogleService-Info.plist` (replace old file)

### 3.2 Update Firebase Cloud Messaging (FCM)
- [ ] In Firebase Console → **Project Settings → Cloud Messaging**
- [ ] Ensure the **APNs key/certificate** is uploaded for the new iOS app
- [ ] Android FCM works automatically with the new `google-services.json`

### 3.3 Update Firebase Options in Code
- [ ] From Firebase Console → Project Settings → get the new config values for both apps
- [ ] Update `lib/utils/firebase_options.dart` with:
  - [ ] New Android `appId`
  - [ ] New Android `apiKey` (if different)
  - [ ] New iOS `appId`
  - [ ] New iOS `apiKey` (if different)
  - [ ] New `iosBundleId`

---

## PHASE 4: Code Changes

### 4.1 Android Native Files
| File | Change |
|------|--------|
| `android/app/build.gradle` (line 33) | `namespace "com.onne.ai"` → new package name |
| `android/app/build.gradle` (line 52) | `applicationId "com.onne.ai"` → new package name |
| `android/app/src/main/kotlin/com/onne/ai/MainActivity.kt` | Update `package` declaration AND move file to new directory matching new package (e.g., `com/newname/app/`) |
| `android/app/google-services.json` | Replace with new file from Firebase (Phase 3) |
| `android/app/src/main/AndroidManifest.xml` (line 38) | Update deep link host if domain changes |

### 4.2 iOS Native Files
| File | Change |
|------|--------|
| `ios/Runner.xcodeproj/project.pbxproj` (lines 502, 686, 714) | `PRODUCT_BUNDLE_IDENTIFIER` → new bundle ID |
| `ios/Runner/GoogleService-Info.plist` | Replace with new file from Firebase (Phase 3) |

### 4.3 Flutter / Dart Code Changes
| File | Line | Change |
|------|------|--------|
| `pubspec.yaml` | 1 | `name: onne` → `name: new_name` (snake_case) |
| All `lib/**/*.dart` files | — | Update ALL `import 'package:onne/...'` → `import 'package:new_name/...'` |
| `lib/utils/firebase_options.dart` | 17–33 | Update Firebase config values (apiKey, appId, iosBundleId, etc.) |
| `lib/utils/global.dart` | 72 | `productId = "com.onne.ai"` → new subscription product ID |
| `lib/utils/global.dart` | 866 | `appleSecret` → new App-Specific Shared Secret (if changed) |
| `lib/controllers/inapp_purchase_controller.dart` | 234 | `bundleId == "com.onne.ai"` → new bundle ID |
| `lib/controllers/inapp_purchase_controller.dart` | 306 | `"com.onne.ai"` → new package name |
| `lib/controllers/inapp_purchase_controller.dart` | 418 | `'com.onne.ai'` → new package name |
| `lib/controllers/inapp_purchase_controller.dart` | 550 | `bundleId == "com.onne.ai"` → new bundle ID |
| `lib/controllers/match_controller.dart` | 889 | Play Store URL → `id=com.newname.app` |
| `lib/controllers/match_controller.dart` | 889 | App Store URL → new Apple App ID (replaces `id6529546406`) |
| `assets/credentials/firebase-service-account.json` | — | Replace with new service account key (Phase 1.4) |

---

## PHASE 5: Build, Test & Publish

### 5.1 Build
- [ ] Run `flutter clean`
- [ ] Run `flutter pub get`
- [ ] Build Android: `flutter build appbundle`
- [ ] Build iOS: `flutter build ios`

### 5.2 Testing (Critical)
- [ ] ✅ App launches correctly on Android
- [ ] ✅ App launches correctly on iOS
- [ ] ✅ **Push notifications** work on Android (FCM)
- [ ] ✅ **Push notifications** work on iOS (FCM + APNs)
- [ ] ✅ **In-App Purchase** — Android subscription flow (use test track / license testers)
- [ ] ✅ **In-App Purchase** — iOS subscription flow (use Sandbox testers in TestFlight)
- [ ] ✅ **Deep links** work (password reset via `security.onne.ai`)
- [ ] ✅ Login / Sign up flow works
- [ ] ✅ All existing features work as expected

### 5.3 Publish
- [ ] Upload AAB to Google Play Console → **Internal Testing** track first
- [ ] Upload to **TestFlight** for iOS testing
- [ ] Complete store listings on both platforms
- [ ] After successful testing → promote to **Production**

---

## ⚠️ Important Notes

1. **Existing users will NOT auto-migrate** — they'll need to download the new app.
2. **Existing paid subscriptions will NOT transfer** — users must cancel old subscription and re-subscribe on the new app.
3. **The backend API does NOT need changes** — the server doesn't care about the package name.
4. **The domain (onne.ai) can stay the same** — deep links and website URLs are independent of the package name.
5. **Privacy Policy & Terms URLs** (`onne.ai/privacy_policy`, `onne.ai/terms_of_service`) — no changes needed if the domain stays the same.
6. **Estimated timeline**: 2–4 days (mostly waiting for Play Store identity verification + IAP review).
