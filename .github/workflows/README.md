# GitHub Actions Workflows

This directory contains CI/CD workflows for the Close Deal Flutter application.

## Workflows

### CI (`ci.yml`)

Main continuous integration workflow that runs on every push and pull request to `main` and `develop` branches.

**Jobs:**

1. **Test & Lint** (`test`)
   - Runs on Ubuntu
   - Checks code formatting
   - Analyzes code with `flutter analyze`
   - Runs all tests with `flutter test`

2. **Build Android** (`build-android`)
   - Runs on Ubuntu
   - Builds release APK and App Bundle
   - Uploads artifacts for download

3. **Build iOS** (`build-ios`)
   - Runs on macOS
   - Builds iOS app (without code signing)
   - Uploads build artifacts

## Artifacts

Build artifacts are available for download from the Actions tab:
- Android APK: `android-apk`
- Android App Bundle: `android-appbundle`
- iOS Build: `ios-build`

Artifacts are retained for 7 days.

## Requirements

- Flutter SDK 3.10.1
- Java 17 (for Android builds)
- CocoaPods (for iOS builds)

## Notes

- iOS builds are created without code signing. For App Store distribution, you'll need to configure code signing certificates.
- Firebase and Google Maps API keys are required for full functionality but are not needed for basic builds.

