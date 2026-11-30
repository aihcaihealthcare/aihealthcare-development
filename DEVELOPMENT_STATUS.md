# README-aligned development status

This branch provides an **offline prototype**, not an operational emergency service.

## Implemented
- Flutter Material 3 home/navigation
- Donor search placeholder that explicitly states no verified live data is connected
- Validated local-session blood-request form (no networking and no misleading sent-alert confirmation)
- Safety, privacy and medical guidance
- Honest account/setup placeholders
- Widget smoke test and GitHub Actions debug APK build pipeline

## Required before production
1. Provision Firebase project, enable Authentication and Firestore, and configure Android app with FlutterFire CLI. Keep tokens and privileged credentials out of Git.
2. Design authenticated donor registration, verified blood-bank roles, and restrictive Firestore security rules.
3. Add consent-based approximate location and vetted donor/blood-bank listings; never expose exact addresses without consent.
4. Implement authenticated emergency request workflow with throttling, abuse protections, audit trails and monitored push delivery. Avoid claiming alerts were delivered without receipt.
5. Add secure chat and appropriately scoped AI assistant through a protected server-side API; never embed AI API secrets in Flutter app.
6. Add optional health tracking, localized translations and smartwatch integration with explicit user consent.
7. Clinically review all donation/compatibility content; enforce relevant privacy rules.
8. Add integration/device tests, app signing and release builds.

## APK
Actions workflow `.github/workflows/android-apk.yml` uploads a debug APK on pushes or manual dispatch. From GitHub > Actions > Android APK (prototype) > successful run > Artifacts, download `ai-health-care-debug-apk`. An APK becomes available only after the workflow succeeds.

This prototype deliberately does not manufacture donor locations, medical advice, or successful emergency notifications.
