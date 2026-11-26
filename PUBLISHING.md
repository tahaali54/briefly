# Publishing Briefly to Google Play

## Release identity

- Application ID / package name: `dev.builtbytaha.briefly`
- App name: `Briefly`
- Version: `0.1.0` (`versionCode 1`)
- AAB: `build/app/outputs/bundle/release/app-release.aab`
- Upload keystore: `android/app/upload-keystore.jks`
- Signing properties: `android/key.properties`

The keystore and signing properties are excluded from Git. Back them up outside the project. Losing the upload keystore can prevent future updates.

## 1. Revoke and replace the exposed Gemini key

The original API key was previously embedded directly in source code. Revoke it in Google AI Studio or Google Cloud Console, create a new API key, then add an Android restriction:

1. Restrict the key to Android apps.
2. Add package name `dev.builtbytaha.briefly`.
3. Add the upload certificate SHA-1 fingerprint:
   `44:FA:FF:C0:6E:AC:E6:FF:49:2E:32:39:16:BE:E2:2D:C5:4C:CD:2E`
4. Restrict the API key to the Generative Language API.

Then rebuild:

```sh
flutter build appbundle --release --dart-define-from-file=.env.json
```

For a secure production architecture, place Gemini behind your own backend. An API key supplied with `--dart-define` is still present in the app binary and should be restricted to the application package and signing certificate.

## 2. Create app assets

Prepare:

- High-resolution icon: 512 × 512 PNG
- Feature graphic: 1024 × 500 PNG
- Phone screenshots: at least 2, using PNG or JPEG
- Short description: up to 80 characters
- Full description: up to 4000 characters
- A valid privacy-policy URL

The privacy policy must disclose that the app sends news prompts to Gemini and state how network/API data is handled.

## 3. Create the Play Console app

1. Open https://play.google.com/console and sign in.
2. Create a Google Play Developer account if needed and pay the one-time registration fee.
3. Select **Create app**.
4. Enter app name `Briefly`.
5. Choose the default language and app type **App**.
6. Choose **Free** unless you configure payments.
7. Accept the declarations and create the app.

## 4. Complete required store setup

In **Policy and programs → App content** (label names may vary), complete:

- Privacy policy
- App access: state whether a login is required; this app does not require one
- Ads declaration
- Content rating questionnaire
- Target audience
- Data safety: disclose internet/network use and Gemini API processing
- Government apps, if applicable

In **Grow → Store presence → Main store listing**, provide the app name, descriptions, icon, feature graphic, screenshots, and support email.

## 5. Upload to Internal testing

1. Open **Testing → Internal testing**.
2. Select **Create new release**.
3. Upload `build/app/outputs/bundle/release/app-release.aab`.
4. Enter release name `0.1.0 (1)` and a short release note.
5. Review and start the rollout.

## 6. Add internal testers

1. Open **Testing → Internal testing → Testers**.
2. Create or select an internal testers email list.
3. Add tester Google account email addresses.
4. Save the list.
5. Copy the opt-in URL shown under the tester list.

## 7. Install on a tester device

1. Send the opt-in URL to each tester.
2. The tester opens the URL while signed in with the listed Google account.
3. The tester accepts the invite.
4. The tester follows **Download it on Google Play**.
5. Install **Briefly** from Play Store.

To update the app later, increment `version` and `versionCode` in `pubspec.yaml`, rebuild, and upload a new internal release.

## Build with local environment file

To build the release bundle using a local environment file, run:

```sh
flutter build appbundle --release --dart-define-from-file=.env.json
```
