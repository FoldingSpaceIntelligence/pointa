# Release process

The official Android APK and unsigned HarmonyOS HAP are built by
`.github/workflows/release.yml` when a version tag is pushed.

## Release branch policy

`main` is the release branch and the only source of official releases. `dev`
is the integration branch: changes reach `main` only after review and green
CI. A release tag must point at a commit that is reachable from `main`; the
workflow rejects tags that are not ancestors of `main`.

`v1.0.2` was tagged on `dev` before this guard existed. That tag, its GitHub
Release, and earlier published tags stay where they are; the guard applies to
new tags only. Never move or re-point an already published tag.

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
- `GLOBAL_AAB_ENCRYPTION_PASSPHRASE` — passphrase used only to AES-256 encrypt the paid global AAB before it is uploaded as a workflow artifact (generate with `openssl rand -base64 32`, keep it in offline password storage). The release job fails closed when this secret is missing; plaintext AAB is never uploaded.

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

The TestFlight lane targets the native iOS app (`ios/Pointa.xcodeproj`):

```bash
fastlane ios beta
```

The lane regenerates `ios/Pointa.xcodeproj` from `ios/project.yml` with
`xcodegen generate` before `build_app` and fails if that step fails. Install
XcodeGen first (`brew install xcodegen`). Never archive or upload from the
checked-in project as-is: version bumps only edit `ios/project.yml`, so the
checked-in `project.pbxproj` can still carry an older version and build number.
Run the same `cd ios && xcodegen generate` before any manual `xcodebuild
archive`; CI already does this before its iOS jobs.

Before archiving, generate the ignored `ios/Config/ServerSecrets.xcconfig` so
the Release build carries the bundled official signaling URL (do not commit the
file or the endpoint):

```bash
POINTAT_SERVER_URL='wss://<official-endpoint>' node ios/scripts/generate-server-secret.mjs
```

`-allowProvisioningUpdates` and uploads require explicit owner approval per
release: the flag lets Xcode create or download provisioning profiles on the
Apple Developer account, and `fastlane ios beta` uploads to TestFlight. Never
commit App Store Connect keys, certificates, profiles, or `.env` files.

## Publish a release

1. Update Android and HarmonyOS `versionCode`/`versionName`, the iOS marketing
   version, and the matching section in `CHANGELOG.md` on `dev`.
2. Run the Android and HarmonyOS tests and builds locally; wait for green CI.
3. Open a pull request from `dev` to `main`, get review, and merge it. Never
   force-push `main`.
4. On `main`, create and push an annotated tag:

```bash
git tag -a v0.9.2 -m "pointa v0.9.2"
git push origin v0.9.2
```

The workflow first checks that the tagged commit is reachable from `main`, then
verifies the tag and changelog, builds the official APK and HarmonyOS HAP with
the `POINTAT_SERVER_URL` secret, checks that the endpoint did not leak as
plaintext, generates SHA-256 files, and publishes both artifacts in the GitHub
Release. A tag created on `dev` or a feature branch is rejected.

The same tag workflow also builds the signed **global AAB** for Google Play
(`com.pointa.app.global`) with the existing release secrets, verifies its
package/version/signature and official server encoding, then encrypts it with
OpenSSL AES-256-CBC (PBKDF2-HMAC-SHA256, 600000 iterations, random salt) using
the `GLOBAL_AAB_ENCRYPTION_PASSPHRASE` secret. It uploads **only ciphertext**
(`pointa-global-v<versionName>-vc<versionCode>.aab.enc` + `.sha256`) as a
14-day workflow artifact named
`pointa-global-aab-v<versionName>-vc<versionCode>-encrypted`. The plaintext AAB
is never copied into `dist/`, never uploaded as an artifact and never attached
to the public GitHub Release, because the global flavor is the paid app and
artifacts in a public repository are publicly downloadable. Download the
ciphertext as an authorized maintainer, decrypt it with the secret passphrase,
verify the plaintext sha256 from the job summary, and upload it to Google Play
Console with an authorized Play account; the workflow does not upload to Play.
See [docs/GLOBAL_AAB.md](GLOBAL_AAB.md) for setup, decrypt steps, options and
the current-version backfill notes.

Historical note: `v1.0.2` was tagged on `dev` before this guard existed and its
GitHub Release targets `dev`. It stays unchanged; do not move it to `main`.

## Release boundary

- The release APK includes the official signaling endpoint in encoded form.
- The global AAB is a paid Google Play artifact: only its AES-256 ciphertext is uploaded as a 14-day workflow artifact; plaintext is never a public artifact or GitHub Release asset.
- The HarmonyOS HAP includes the same encoded endpoint but remains unsigned;
  sign it with the Huawei release certificate and provisioning profile before
  physical-device installation.
- The encoding prevents casual string inspection; it is not a security boundary.
- The client still needs server-side limits and abuse controls for the official endpoint.
- Self-hosting remains a runtime option, not a separate APK.
