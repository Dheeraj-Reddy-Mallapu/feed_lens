---
trigger: always_on
description: "Build arm64 APK only for local testing/installation; do not generate Android App Bundles (.aab) automatically."
---

# FeedLens Android Build Rule

1. When building FeedLens for verification or device installation, generate **only the release APK** (`flutter build apk --release --target-platform android-arm64 --no-pub`).
2. **Do not build Android App Bundles (`.aab` / `flutter build appbundle`) automatically**—the user handles `.aab` builds and keystore signing manually when ready for Play Store upload.
3. Also keep git commits clean and push changes to `origin/main` on GitHub once tests and APK verification pass.
