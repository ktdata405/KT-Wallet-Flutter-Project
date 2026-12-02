# KT -Wallet

Android-first Flutter starter for a personal document wallet.

## Features
- Original dashboard and wallet UI, light/dark/system themes
- Government IDs, bank cards, vehicle, insurance, education and custom categories
- Add/edit/delete cards, search, favourites, front/back image selection and preview
- Google Sign-In
- Google Drive photo upload (private app folder)
- Google Sheets metadata storage (plain text, as requested)
- Local SQLite cache using sqflite
- Biometric/PIN-ready security settings screen

## Important privacy warning
You selected **plain-text Google Sheets storage**. Anyone who gains access to the spreadsheet can read the stored ID numbers and personal details. Keep the spreadsheet private, restrict sharing, enable 2-step verification, and do not put passwords, CVVs, OTPs or full payment-card security codes in this app. For production, encrypted fields and a backend/token broker are strongly recommended.

## Google Cloud setup
1. Create a Google Cloud project.
2. Enable **Google Sheets API** and **Google Drive API**.
3. Configure OAuth consent screen and create an Android OAuth client.
4. Add your Android package name (`com.ktwallet.app`) and SHA-1/SHA-256 signing fingerprints.
5. Create a **Web application OAuth client ID** as well, and put that client ID in `oauthServerClientId` in `lib/config/app_config.dart`. Keep the Android OAuth client configured with the package name and signing fingerprints.
6. Create a Google spreadsheet with a tab named `Cards` and copy its ID from the URL.
7. Set `spreadsheetId` in `lib/config/app_config.dart`.
8. Install Android dependencies and run:
   ```bash
   flutter pub get
   flutter run
   ```

The app uses the signed-in user's Google OAuth access token to call Drive and Sheets APIs. Google scopes are requested at runtime. The first run asks the user to sign in and grant access.

## Android package
`com.ktwallet.app`

If you change it, update `android/app/build.gradle.kts` and your OAuth Android client.

## Google Sheets columns
The app creates the header row if the sheet is empty:
`id, title, category, holderName, idNumber, issueDate, expiryDate, notes, frontDriveFileId, backDriveFileId, favorite, createdAt, updatedAt`

The app stores the Drive file IDs, not public links. Files are uploaded with private visibility.

## Notes
- This is a complete starter project source, not a prebuilt APK. Build with a current Flutter SDK and Android SDK.
- Google OAuth configuration is account/project-specific and cannot be preconfigured without your credentials.
- The local cache is not encrypted in this starter. Do not use it for real sensitive documents until device-level secure storage/database encryption is added.
