# Release process

Public Android releases are built by `.github/workflows/release.yml` when a version tag is pushed.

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

The workflow recreates the ignored `android/release.keystore` and `android/keystore.properties` files at build time. Signing material must never be committed.

## Publish a release

1. Update `versionCode`, `versionName`, and the matching section in `CHANGELOG.md`.
2. Run the Android tests and build locally.
3. Commit and push `main`.
4. Create and push an annotated tag:

```bash
git tag -a v0.9.2 -m "pointat v0.9.2"
git push origin v0.9.2
```

The workflow verifies the tag, builds a public self-host APK with
`POINTAT_SERVER_URL=''`, generates a SHA-256 file, and creates or updates the
GitHub Release.

## Release boundary

- Public releases contain no official signaling server or TURN credentials.
- Official/private APKs are built separately with `POINTAT_SERVER_URL` in a private environment.
- Do not attach private APKs to public releases.
