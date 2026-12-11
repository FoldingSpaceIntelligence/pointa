# Local Fastlane uploads

Fastlane builds and uploads from this computer. Store credentials outside the
repository or in the ignored `fastlane/.env` file.

## Android: Google Play

Reuse the existing `fastlane-supply` service account already authorized in the
FoldingSpace Play Console account when possible. A Google Cloud service account
and the Google Play Developer API do not add a Google Cloud charge.

If a separate service account is needed later:

1. In Google Cloud, enable the Google Play Android Developer API.
2. Create a service account and download its JSON key.
3. In Play Console, grant that service account access to the `pointa` app with
   permission to release to testing tracks.
4. Store the key outside the repository and restrict it with `chmod 600`.

Copy `fastlane/.env.example` to `fastlane/.env`, then set the real
`POINTAT_SERVER_URL` and `GOOGLE_PLAY_JSON_KEY` path.

On macOS, GUI apps may use a system proxy that Ruby and Fastlane do not read
automatically. If Sparkle or another proxy listens locally, also set
`HTTP_PROXY` and `HTTPS_PROXY` in `fastlane/.env`. The Fastfile applies these
to both Google authentication and Android Publisher API requests.

Validate the credential without uploading anything:

```bash
fastlane android validate_credentials
```

Upload the signed global AAB to internal testing:

```bash
fastlane android play_internal
```

Upload to another track without changing the store listing:

```bash
fastlane android play_upload track:production release_status:draft
```

The lane always tests and builds `com.pointa.app.global`. It fails before
uploading if the WSS URL, signing config, or service-account key is missing.

## iOS: TestFlight

The lane is ready but cannot run until the native iOS project and workspace or
project are present under `ios/`.

Create an App Store Connect team API key with App Manager access, then fill the
`APP_STORE_CONNECT_*`, `IOS_WORKSPACE` or `IOS_PROJECT`, and `IOS_SCHEME` values
in `fastlane/.env`.

```bash
fastlane ios beta
```

For the domestic app, override the defaults:

```bash
fastlane ios beta bundle_id:com.pointa.app.cn scheme:<domestic-scheme>
```

Do not put `.json`, `.p8`, `.p12`, `.mobileprovision`, keystore, or `.env` files
in Git.
