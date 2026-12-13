# Release process

The official Android APK and unsigned HarmonyOS HAP are built by
`.github/workflows/release.yml` when a version tag is pushed.

## Version source

The tag must match `versionName` in both Android and HarmonyOS app metadata:

```text
Tag:              v1.0.2
Android version:  1.0.2
Harmony version:  1.0.2
```

Both `versionCode` values must be increased for every published build.

## Required GitHub Actions secrets

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`
- `POINTAT_SERVER_URL`

The workflow recreates the ignored `android/release.keystore` and `android/keystore.properties` files at build time. Signing material must never be committed.
`POINTAT_SERVER_URL` must be the official `wss://` signaling endpoint. Gradle encodes it into `BuildConfig.DEFAULT_SERVER_URL_OBFUSCATED`, and the client decodes it at runtime.
The same secret is encoded into the HarmonyOS HAP before compilation and then
cleared from the working tree.

The HarmonyOS Command Line Tools archive is downloaded from Huawei's official
distribution service and verified against its published SHA-256 before use.

## Local Store Uploads

Fastlane configuration lives in `fastlane/`. It uploads binaries only and does
not overwrite the store listing maintained in the consoles.

The Android project has two product flavors:

- `domestic`: `com.pointa.app`, used by the public GitHub release;
- `global`: `com.pointa.app.global`, used by Google Play.

After completing the one-time setup in [fastlane/LOCAL.md](../fastlane/LOCAL.md),
validate the Google Play credential without uploading anything:

```bash
fastlane android validate_credentials
```

Then upload the signed global bundle to internal testing with:

```bash
fastlane android play_internal
```

To create a draft on another track:

```bash
fastlane android play_upload track:production release_status:draft
```

The TestFlight lane is defined for the future native iOS project:

```bash
fastlane ios beta
```

## Publish a release

1. Update Android and HarmonyOS `versionCode`/`versionName`, the iOS marketing
   version, and the matching section in `CHANGELOG.md`.
2. Run the Android and HarmonyOS tests and builds locally.
3. Commit and push `main`.
4. Create and push an annotated tag:

```bash
git tag -a v0.9.2 -m "pointa v0.9.2"
git push origin v0.9.2
```

The workflow verifies the tag, builds the official APK and HarmonyOS HAP with
the `POINTAT_SERVER_URL` secret, checks that the endpoint did not leak as
plaintext, generates SHA-256 files, and publishes both artifacts in the GitHub
Release.

## Release boundary

- The release APK includes the official signaling endpoint in encoded form.
- The HarmonyOS HAP includes the same encoded endpoint but remains unsigned;
  sign it with the Huawei release certificate and provisioning profile before
  physical-device installation.
- The encoding prevents casual string inspection; it is not a security boundary.
- The client still needs server-side limits and abuse controls for the official endpoint.
- Self-hosting remains a runtime option, not a separate APK.
