# pointa iOS

Status: **native signaling scaffold in progress**. The room flow and protocol
layer compile and have deterministic tests. ReplayKit capture and WebRTC
transport are not implemented yet.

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
│   ├── Features/Home/       role selection and room flow
│   ├── Networking/          WebSocket client and endpoint decoding
│   └── Protocol/            validated signaling and annotation messages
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
- pointer exchange over the DataChannel with aspect-fit video coordinate
  mapping and a three-second visual lifetime;
- a ReplayKit Broadcast Upload Extension prototype that writes compressed
  screen frames into the App Group for the containing app to feed into WebRTC;
- separate domestic and global build configurations;
- obfuscated endpoint configuration without a plaintext domain in source.

Not implemented:

- production App Group registration and signed-device validation;
- production ReplayKit frame transport (the current JPEG handoff is a
  feasibility implementation);
- custom Picture in Picture rendering for the pointer lens;
- App Store signing and TestFlight upload;
- a physical-device evidence run.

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

## Next device gate

The first physical-device milestone remains a time-boxed ReplayKit spike:

1. Create a Broadcast Upload Extension on a physical device.
2. Send low-frame-rate screen frames through App Group IPC.
3. Connect the containing app to WebRTC and the existing signaling protocol.
4. Verify two-way voice and helper-side guidance.
5. Record latency, battery, thermal behavior, and foreground constraints.
6. Document what the learner sees while remaining in another app.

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
