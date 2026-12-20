# Draw universal links (`https://barqody.com/draw/{id}`)

## App (implemented)

- **Android:** `AndroidManifest.xml` — `https://barqody.com/draw` + `barqody://draw` on `MainActivity` (`android:autoVerify="true"` for HTTPS).
- **iOS:** `Runner.entitlements` — `applinks:barqody.com`; `Info.plist` — `CFBundleURLTypes` for `barqody` scheme; `FlutterDeepLinkingEnabled`.
- **Dart:** `DrawLinkService` (`app_links`) — cold start via `getInitialLink`, warm via `uriLinkStream`; opens `UserDrawDetailScreen` after splash / `MainShell`.

## Server (required for verified App Links)

Host at `https://barqody.com/.well-known/assetlinks.json` (Android) and `https://barqody.com/.well-known/apple-app-site-association` (iOS), with your release package name / team ID / bundle ID.

Until those files are live, custom scheme `barqody://draw/{id}` and manual HTTPS taps may still work on some devices; **verified universal links** need DNS + hosted association files.