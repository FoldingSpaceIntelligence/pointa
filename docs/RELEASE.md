# Release process

The official Android APK is built by `.github/workflows/release.yml` when a version tag is pushed.

## Version source

The tag must match `versionName` in `android/app/build.gradle`:

```text
Tag:          v0.9.2
versionName:  0.9.2
```

`versionCode` must still be increased for every published APK.

## Required GitHub Actions secrets

- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`
- `POINTAT_SERVER_URL`

The workflow recreates the ignored `android/release.keystore` and `android/keystore.properties` files at build time. Signing material must never be committed.
`POINTAT_SERVER_URL` must be the official `wss://` signaling endpoint. Gradle encodes it into `BuildConfig.DEFAULT_SERVER_URL_OBFUSCATED`, and the client decodes it at runtime.

## Publish a release

1. Update `versionCode`, `versionName`, and the matching section in `CHANGELOG.md`.
2. Run the Android tests and build locally.
3. Commit and push `main`.
4. Create and push an annotated tag:

```bash
git tag -a v0.9.2 -m "pointa v0.9.2"
git push origin v0.9.2
```

The workflow verifies the tag, builds the official APK with the
`POINTAT_SERVER_URL` secret, checks that the endpoint did not leak as plaintext,
generates a SHA-256 file, and creates or updates the GitHub Release with one APK.

## Release boundary

- The release APK includes the official signaling endpoint in encoded form.
- The encoding prevents casual string inspection; it is not a security boundary.
- The client still needs server-side limits and abuse controls for the official endpoint.
- Self-hosting remains a runtime option, not a separate APK.
