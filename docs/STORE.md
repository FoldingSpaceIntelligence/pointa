# App identity and store notes

This is an engineering checklist, not legal advice. Confirm current
requirements with each distribution platform and the relevant regulator before
submitting.

## Canonical app identity

Use the following identifiers when preparing builds, store listings, signing
profiles, and APP filing materials:

| Product | Platform | Market | Identifier | Price |
|---|---|---|---|---|
| 指点一下 | Android | Mainland China | `com.pointa.app` | Free |
| pointa | Android | Google Play / overseas | `com.pointa.app.global` | US$4.99 paid up front |
| 指点一下 | iOS | Mainland China | `com.pointa.app.cn` | Free |
| pointa | iOS | Outside mainland China | `com.pointa.app.global` | US$4.99 paid up front |
| 指点一下 | HarmonyOS | Mainland China | `com.pointa.app.hos` | Free |

The platform and release strategy is defined in [PLATFORMS.md](PLATFORMS.md).
Each identifier above still needs the corresponding store record and release
evidence before it can be described as shipped.

The Chinese and overseas iOS products use separate App Store Connect records.
They may share the same Apple Distribution certificate, but each app needs its
own App ID and provisioning profile. The overseas product is a paid download,
not a free app with an in-app unlock.

Android market builds should use separate application ID flavors so domestic
store metadata, pricing, and release checks cannot accidentally ship under the
overseas identity.

HarmonyOS requires its package name to differ from the Android package name.
`com.pointa.app.hos` is therefore the HarmonyOS identity; it should not be
replaced with `com.pointa.app` in an AppGallery project.

The old `com.pointat.app` package belongs to pre-0.10 test builds and must not
be used for new store listings or APP filing.

Private signing keys, keystores, profiles, and passwords must stay outside the
repository.

## Created store records

The following records were created on 2026-12-11 as empty app shells. A created
record is not a submitted or approved release.

| Store | Record ID | Listing name | Identifier | Current state |
|---|---|---|---|---|
| Google Play | `4974105262012220112` | pointa | `com.pointa.app.global` | Draft; merchant agreement submitted; US$4.99 price saved; 173 regions targeted; versionCode 19 uploaded to internal testing |
| App Store Connect | `6845852957` | 指点一下 | `com.pointa.app.cn` | Free; Mainland China only; listing and privacy complete; no build uploaded |
| App Store Connect | `6845853338` | pointa: remote help | `com.pointa.app.global` | US$4.99; 174 regions outside Mainland China; listing and privacy complete; no build uploaded |
| Xiaomi Open Platform | `2882303761520626008` | 指点一下 | `com.pointa.app` | Application shell created; no APK or review submission |

Apple's global `pointa` listing name was already in use, so the overseas App
Store record uses `pointa: remote help`. The in-app brand remains `pointa`, and
the listing name can be changed later if the name becomes available.

The Google Play store listing draft contains the English title, descriptions,
512x512 icon, 1024x500 feature graphic, and six real Android screenshots. The
app-content declarations are complete, including privacy, no login, no ads,
content rating, target audience, data safety, government/financial/health
declarations, and Advertising ID. The merchant profile is staged with the
company payments profile, Computer Software category, website, support email,
and `POINTA` statement name. The merchant agreement has been submitted, the
US$4.99 price has been saved, and 173 eligible regions have been targeted.
Mainland China is not available to paid Google Play apps, so it remains
unselected. The targetSdk 36 global AAB was uploaded to the internal testing
track with Fastlane; no production build has been submitted for review.

Both App Store records use Utilities and Productivity categories and have
completed listing/privacy data. The overseas app is priced at US$4.99 and
excludes Mainland China. The domestic app is free and limited to Mainland
China. Neither App Store record has a build or screenshots yet.

The Xiaomi application shell exists so the domestic package identity can be
validated, but no APK has been uploaded and no review has been submitted. Wait
for APP filing before submitting the domestic release.

## HarmonyOS release signing

The HarmonyOS release signing identity was created on 2026-12-11:

| Item | Value |
|---|---|
| AppGallery APP ID | `6917624142341202375` |
| Package name | `com.pointa.app.hos` |
| Certificate | `pointa-harmony-release-20261211` |
| Profile | `pointa-harmony-release-profile-20261211` |
| Certificate SHA-1 | `75:9B:6B:20:45:98:5D:C9:9D:20:3D:23:A1:0C:FB:99:51:FA:88:5F` |
| Certificate SHA-256 | `29:2F:22:25:5B:B5:08:98:66:98:3F:58:26:E3:97:29:F1:DE:70:B8:21:8A:59:14:72:BE:CE:62:0F:0E:A9:FC` |
| Certificate MD5 | `8A:73:B0:C3:61:F9:51:A4:61:E8:63:7C:3E:0A:E3:DC` |
| Expiry | 2029-12-11 |

The `.p12`, issued `.cer`, CSR, password, and `.p7b` profile are stored in the
company's signing-material directory, not in this repository.

## Is pointa a standalone app?

No. pointa uses:

- a WebSocket signaling server;
- WebRTC media and optional TURN relay;
- microphone and screen capture;
- a network path between two devices.

No login does not make an app offline. pointa cannot honestly be submitted as a fully standalone/offline app while keeping its remote-help functionality.

## APP filing

Apps that provide internet information services in mainland China are subject to the Ministry of Industry and Information Technology APP filing process. The filing portal is:

- https://beian.miit.gov.cn/

The app distribution platform must verify filing before distributing a covered app. The backend domain may also need its own domain/ICP filing when hosted in mainland China; verify this with the cloud provider.

Expected materials usually include:

- developer/company identity;
- app name, package name, platform, and signature information;
- service domain and backend details;
- privacy policy and permission explanations;
- APP filing number once issued.

For the mainland-China `指点一下` filing, use the domestic identifiers above.
Do not file the overseas iOS Bundle ID as the domestic app identity.

## Xiaomi review considerations

- Register a Xiaomi Open Platform developer account.
- Check the current Xiaomi submission form for required qualifications. Software copyright or a valid authorization is commonly requested.
- Disclose screen sharing, microphone, notifications, and overlay access with clear in-app purpose text.
- Explain that the helper can see the learner's screen but cannot control the device.
- Provide a reachable privacy policy and support channel.
- Use the official release APK for store submission. It includes the official service by default, while advanced users may switch to a self-hosted server.

## Current product advantages

- No account or login system.
- No cloud recording or screen-content storage.
- No device list or remote-control capability.
- Session-specific system screen-sharing consent.
- Mandatory overlay-permission explanation before capture starts.

These simplify the privacy review, but they do not remove APP filing because the product is networked.
