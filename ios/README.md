# pointa iOS

Status: **native end-to-end prototype**. Android and iOS now share signaling,
the WebRTC media path, pointer annotations, and the same home/call interaction
model. The remaining physical-device gate is validating ReplayKit screen
frames from a signed iPhone into the Android client.

This directory uses one Swift source tree to produce two App Store products:

| Scheme | Product | Bundle ID | Price |
|---|---|---|---|
| `PointaDomestic` | 指点一下 | `com.pointa.app.cn` | Free |
| `PointaGlobal` | pointa: remote help | `com.pointa.app.global` | US$4.99 paid up front |

The products need separate App IDs, provisioning profiles, App Store Connect
records, and regional availability. Distribution material stays outside this
repository.

## Current implementation

```text
ios/
├── project.yml              XcodeGen project definition
├── Config/                  domestic and global build settings
├── Pointa/
│   ├── App/                 SwiftUI entry and visual system
│   ├── Features/Home/       role selection, room flow, server configuration
│   ├── Features/Learner/    six-digit room and screen-broadcast entry
│   ├── Features/Teacher/    room-code keypad
│   ├── Features/Session/    call UI, remote video, and ReplayKit frame bridge
│   ├── Networking/          WebSocket, ICE, and WebRTC transport
│   └── Protocol/            validated signaling and annotation messages
├── PointaBroadcast/         ReplayKit Broadcast Upload Extension
└── PointaTests/             protocol and configuration tests
```

Implemented:

- six-digit room creation and joining;
- `register`, `join`, `signal`, and `bye` client messages;
- validation for registered, paired, signal, peer-left, expired, and error
  server messages;
- normalized annotation parsing with a three-second TTL cap;
- pointer-lens geometry with edge clamping, normalized coordinate mapping, and
  drag bounds;
- a draggable and resizable SwiftUI pointer-lens lab that focuses and magnifies
  the latest remote annotation;
- WebRTC M159 Swift Package integration with audio, screen video source,
  annotations DataChannel, SDP/ICE signaling, and remote video rendering;
- Android-to-iOS screen video, iOS-to-Android annotations, and return-to-home
  behavior verified in a local cross-platform run;
- pointer exchange over the DataChannel with aspect-fit video coordinate
  mapping and a three-second visual lifetime;
- a ReplayKit Broadcast Upload Extension prototype that writes compressed
  screen frames into the App Group for the containing app to feed into WebRTC;
- a system Picture in Picture pointer lens on the learner device that follows
  Android annotations, magnifies the target, and remains visible after returning
  to the Home Screen;
- a single-page learner flow: start the system broadcast first, then generate
  and share the room code;
- separate domestic and global build configurations;
- registered App Group capability shared by the app and broadcast extension;
- obfuscated endpoint configuration without a plaintext domain in source.

Not implemented:

- production ReplayKit frame transport (the current JPEG handoff is a
  feasibility implementation);
- final signed-iPhone coverage of PiP placement, annotation latency, and battery
  behavior across iOS versions;
- App Store signing and TestFlight upload;

## Generate and build

Install XcodeGen once, then regenerate the checked-in project after changing
`project.yml`:

```bash
brew install xcodegen
cd ios
xcodegen generate
```

Build the domestic simulator app:

```bash
xcodebuild \
  -project Pointa.xcodeproj \
  -scheme PointaDomestic \
  -destination 'generic/platform=iOS Simulator' \
  -derivedDataPath .derivedData \
  CODE_SIGNING_ALLOWED=NO \
  build
```

Build and install a signed phone build with the company development team:

```bash
xcodebuild \
  -project Pointa.xcodeproj \
  -scheme PointaDomestic \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -derivedDataPath .derivedDataDevice \
  -allowProvisioningUpdates \
  build
```

The domestic app and extension use the shared App Group
`group.com.pointa.app.cn`. Both App IDs must keep the App Groups capability
enabled when signing changes.

Run protocol tests on an installed simulator:

```bash
xcodebuild \
  -project Pointa.xcodeproj \
  -scheme PointaDomestic \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -derivedDataPath .derivedData \
  test
```

## Network configuration

Debug builds can read `POINTAT_SERVER_URL` from the Xcode scheme environment.
Release builds decode `PointaServerURLObfuscated`, which is supplied through the
`POINTA_SERVER_URL_OBFUSCATED` build setting. Never commit the official endpoint
or TURN credentials in an xcconfig file.

For an official local device build, generate the ignored encoded config from
the deployment secret:

```bash
POINTAT_SERVER_URL='wss://<official-endpoint>' \
  node scripts/generate-server-secret.mjs
```

`Config/ServerSecrets.xcconfig` is ignored by Git. The checked-in configs only
provide an empty fallback.

## Next device gate

The remaining physical-device milestone is:

1. Start the signed Broadcast Upload Extension on a physical iPhone.
2. Verify App Group frames reach the containing app and Android renders them.
3. Verify Android annotations return to the iPhone session.
4. Record latency, battery, thermal behavior, and foreground constraints.
5. Document what the learner sees while remaining in another app.

Do not promise feature parity with Android. A normal iOS app cannot reproduce
Android's system-wide, non-touchable overlay model.

## Collaboration boundary

- Start on `spike/ios-replaykit` or a focused feature branch.
- Open a draft pull request against `dev`.
- Use a personal development certificate for local device builds.
- Never commit distribution private keys, provisioning profiles, or store
  credentials.
- Add physical-device evidence before claiming that ReplayKit or WebRTC works.
- The prepared Fastlane TestFlight lane cannot run until signing and an archive
  have been verified.

See [iOS research](../docs/IOS.md), [platform strategy](../docs/PLATFORMS.md),
and [collaboration rules](../docs/COLLABORATION.md).
