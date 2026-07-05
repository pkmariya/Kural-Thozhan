# Deploying குறள் காட்டும் வழி to Android & iOS

A step-by-step guide to take this Flutter app from your Mac to real devices and to
the app stores. It's written to be followed in order. You have a Mac, so both the
Android and iOS paths are available to you locally.

---

## 0. One-time setup on your Mac

### 0.1 Install Flutter
1. Download Flutter for macOS from https://docs.flutter.dev/get-started/install/macos
   and unzip it (e.g. to `~/development/flutter`).
2. Add it to your PATH (in `~/.zshrc`):
   ```bash
   export PATH="$HOME/development/flutter/bin:$PATH"
   ```
   Then open a new terminal and run `flutter --version`.
3. Run the doctor and fix anything it flags:
   ```bash
   flutter doctor
   ```

### 0.2 Android toolchain
1. Install **Android Studio** (https://developer.android.com/studio).
2. In Android Studio → *Settings → Languages & Frameworks → Android SDK*, install
   an SDK Platform and the *Android SDK Command-line Tools*.
3. Accept licenses:
   ```bash
   flutter doctor --android-licenses
   ```

### 0.3 iOS toolchain (Mac only)
1. Install **Xcode** from the Mac App Store.
2. Then run:
   ```bash
   sudo xcodebuild -license accept
   sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
   brew install cocoapods    # if you don't have Homebrew: https://brew.sh
   ```

### 0.4 Generate the native project folders
This repo ships the Dart code and assets but not the platform folders. Generate them
once (this does **not** overwrite your existing `lib/`, `assets/` or `pubspec.yaml`):
```bash
cd app
flutter create --project-name kural_thozhan --org com.yourname --platforms=android,ios .
flutter pub get
flutter run          # sanity check on a simulator/emulator
```
Pick your own reverse-domain `--org` (e.g. `com.mariya`). Combined with the project
name it forms your **application/bundle id** — `com.yourname.kural_thozhan`. Choose it
now; changing it later is painful.

---

## 1. Prepare the app for release

### 1.1 App name & icon
- **Display name / icon:** the easiest way is the `flutter_launcher_icons` package.
  Add a 1024×1024 icon at `assets/icon/icon.png`, then in `pubspec.yaml`:
  ```yaml
  dev_dependencies:
    flutter_launcher_icons: ^0.14.1
  flutter_launcher_icons:
    image_path: "assets/icon/icon.png"
    android: true
    ios: true
  ```
  Run: `dart run flutter_launcher_icons`.
- **Version:** set in `pubspec.yaml` as `version: 1.0.0+1`. The part before `+` is the
  user-visible version; the number after `+` is the build number and must increase
  with every upload to the stores.

---

## 2. Android → Google Play

### 2.1 Create a signing key (one time)
```bash
keytool -genkey -v -keystore ~/kural-upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Keep this file and its passwords safe — you need the same key for every future update.

Create `app/android/key.properties` (do **not** commit it to git):
```
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=/Users/YOUR_NAME/kural-upload-keystore.jks
```

Wire it into `app/android/app/build.gradle` (above `android {`):
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}
```
and inside `android { ... }` replace the debug signing of the release build:
```gradle
signingConfigs {
    release {
        keyAlias keystoreProperties['keyAlias']
        keyPassword keystoreProperties['keyPassword']
        storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
        storePassword keystoreProperties['storePassword']
    }
}
buildTypes {
    release {
        signingConfig signingConfigs.release
    }
}
```

### 2.2 Build the release bundle
```bash
flutter build appbundle --release
# output: build/app/outputs/bundle/release/app-release.aab
```
(Use `flutter build apk --release` if you only want a sideloadable APK for testing.)

### 2.3 Publish on Google Play
1. Create a **Google Play Console** account at
   https://play.google.com/console — a **one-time $25** registration fee, no annual
   charge. Personal accounts created now must also complete Google's testing
   requirement (run a **closed test with at least 12 testers for 14 days**) before you
   can apply for production access — so start that test early.
2. *Create app* → fill store listing (name, short & full description, screenshots,
   512×512 icon, feature graphic), content rating, data-safety form, and privacy
   policy URL.
3. *Testing → Closed testing* → create a release → upload `app-release.aab` → add your
   testers → roll out. After the 12-tester / 14-day window, promote to **Production**.
4. Google reviews the app; once approved it goes live.

---

## 3. iOS → App Store (on your Mac)

### 3.1 Enrol in the Apple Developer Program
- Enrol at https://developer.apple.com/programs/ — **$99 per year**. Enrolment can
  take a day or two to be approved.

### 3.2 Configure signing in Xcode
```bash
open ios/Runner.xcworkspace
```
In Xcode → *Runner target → Signing & Capabilities*:
- Tick **Automatically manage signing**.
- Select your **Team** (your Apple Developer account).
- Confirm the **Bundle Identifier** matches `com.yourname.kural_thozhan`.

### 3.3 Register the app on App Store Connect
1. Go to https://appstoreconnect.apple.com → *Apps → +* → *New App*.
2. Choose iOS, the bundle id from step 3.2, app name, primary language, and SKU.

### 3.4 Build & upload
```bash
flutter build ipa --release
```
Then either:
- open `build/ios/archive/Runner.xcarchive` in **Xcode → Organizer → Distribute App**, or
- upload directly with **Transporter** (free on the Mac App Store) using the generated
  `.ipa` in `build/ios/ipa/`.

### 3.5 Submit for review
1. In App Store Connect, complete the listing: screenshots (per device size),
   description, keywords, support URL, privacy policy, and the App Privacy questions.
2. Attach the uploaded build to a version and **Submit for Review**.
3. Apple review typically takes a day or two. On approval, release it (manually or
   automatically).

> Tip: use **TestFlight** (in App Store Connect) to send the build to yourself and
> testers first, before the public release.

---

## 4. Fast path without heavy local tooling (optional)

If you'd rather not manage Xcode/Gradle build details, **Codemagic** or
**Fastlane** can build and upload both platforms via CI. For a first release, though,
the local steps above are the most transparent and don't need any extra accounts.

---

## 5. Shipping updates later

1. Make your changes.
2. Bump the version in `pubspec.yaml` (e.g. `1.0.1+2` — the build number **must**
   increase).
3. Rebuild (`flutter build appbundle` / `flutter build ipa`).
4. Upload the new build to Play Console / App Store Connect and submit.

---

## Cost summary

| Platform | Fee | Notes |
|---|---|---|
| Google Play | **$25 one-time** | No annual charge. New personal accounts need a 12-tester / 14-day closed test first. |
| Apple App Store | **$99 / year** | Required to publish and keep the app live. |

*(Fees verified July 2026 — see sources in the chat message that accompanied this guide.)*
