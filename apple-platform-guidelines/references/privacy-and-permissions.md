# Privacy & permissions

Official sources: https://developer.apple.com/design/human-interface-guidelines/privacy and https://developer.apple.com/documentation/bundleresources/privacy-manifest-files

## Principles

- **Data minimisation** — collect only what the feature needs. Prefer on-device processing.
- **Transparency** — tell users what you collect and why, in context.
- **Control** — users can decline, change their mind (Settings) and delete their data/account.
- Apps must work as well as possible when a permission is denied (degrade gracefully, explain how to enable later).

## Requesting permissions

1. Ask **in context**, right before the feature needs it — triggered by a user action (e.g. tapping "Scan").
2. Optionally show a short **pre-permission explanation** screen in your own UI first, with a button that triggers the system prompt. Don't fake the system dialog, and don't use words like "Allow" on a button that doesn't actually prompt.
3. Never ask for several permissions at launch.
4. If denied: show what's missing and a button that opens Settings (`UIApplication.openSettingsURLString`). Don't nag.

### Prefer permission-free APIs

| Need | Use instead of full access |
|---|---|
| Pick photos | `PhotosPicker` (no photo library permission needed) |
| Pick contacts | `ContactAccessPicker` / limited access, or `CNContactPickerViewController` |
| Location once | `CLLocationButton` / "When In Use" + approximate location when precise isn't needed |
| Add calendar event | `EventKitUI` editor / write-only access |
| Paste | `PasteButton` (avoids the paste prompt) |

### Purpose strings (`Info.plist`)

Required for every protected resource; a missing one crashes the app. Be specific about *what* and *why*:

- Bad: "Appen behöver kameran."
- Good: "Kameran används för att skanna streckkoden på föremålet så att du slipper skriva in ID manuellt."

Common keys: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription`, `NSLocationWhenInUseUsageDescription`, `NSContactsUsageDescription`, `NSMicrophoneUsageDescription`, `NSFaceIDUsageDescription`, `NSBluetoothAlwaysUsageDescription`, `NSCalendarsWriteOnlyAccessUsageDescription`, `NSUserTrackingUsageDescription`. Localise them (e.g. Swedish + English via `InfoPlist.xcstrings`).

## Privacy manifest (`PrivacyInfo.xcprivacy`)

- Required since May 2024 for App Store uploads. Xcode merges the app's and SDKs' manifests into a privacy report at archive time.
- Contains:
  - `NSPrivacyTracking` — whether the app/SDK tracks (Apple's definition).
  - `NSPrivacyTrackingDomains` — domains used for tracking (blocked until ATT consent).
  - `NSPrivacyCollectedDataTypes` — data types collected, linked to identity?, used for tracking?, purposes.
  - `NSPrivacyAccessedAPITypes` — **required-reason APIs** used and approved reason codes.
- Required-reason API categories include: file timestamp APIs, system boot time, disk space, active keyboards, **UserDefaults**. Almost every app uses UserDefaults → declare `NSPrivacyAccessedAPICategoryUserDefaults` with reason `CA92.1` (access info from the app itself).
- Listed third-party SDKs (e.g. Firebase, Alamofire, SDWebImage…) must include their own manifest **and signature**. Keep SDKs updated.
- Upload errors like ITMS-91053 (missing API declaration) or ITMS-91061 (SDK missing manifest) mean the manifest is incomplete.

## App Tracking Transparency (ATT)

- "Tracking" = linking data from your app with data from other companies' apps/sites for ads or ad measurement, or sharing with data brokers.
- Requires `AppTrackingTransparency` prompt + `NSUserTrackingUsageDescription` **before** tracking. No IDFA without consent.
- Don't incentivise or gate features behind accepting, and don't show a custom prompt that mimics it.

## Accounts & sign-in

- **Account deletion (5.1.1(v))**: if users can create an account, they must be able to start deletion inside the app (easy to find, e.g. Settings → Account → Delete account). Temporary deactivation alone isn't enough. If you use Sign in with Apple, revoke the token via the REST API on deletion.
- **Login services (4.8)**: if you offer third-party/social login (Google, Facebook…), also offer an option that limits data to name + email, allows hiding the email and doesn't track — **Sign in with Apple** meets this. Exceptions: your own company account system only, enterprise/education/government accounts, and citizen ID/bank ID logins (e.g. BankID, Freja) used for legal identification.
- Don't require login for features that don't need an account (5.1.1).
- Use **Passkeys** (`ASAuthorizationPlatformPublicKeyCredentialProvider`) and Password AutoFill (`textContentType(.username/.password/.newPassword)`) where possible.

## Data storage & security

- Secrets/tokens in the **Keychain**, never in UserDefaults or plain files.
- Use Data Protection (default `completeUntilFirstUserAuthentication`; `complete` for sensitive files).
- All network traffic over HTTPS (App Transport Security on; avoid broad exceptions).
- Don't log personal data. Mask sensitive fields in screenshots/app switcher if needed (e.g. hide on `scenePhase == .inactive`).
- Biometric auth via `LocalAuthentication` with a fallback.

## GDPR (Sweden/EU)

App Store rules come on top of GDPR: legal basis, privacy policy, register of processing, data processing agreements with SDK vendors, data subject rights (access, deletion, export). For a Swedish public-sector app also check the agency's own policies and requirements from DIGG / IMY.
