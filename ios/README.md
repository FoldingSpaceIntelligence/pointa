# iOS client planning placeholder

Status: **planning only, not implemented**.

This directory exists to reserve the iOS platform boundary and document the
first implementation plan. It intentionally contains no Xcode project, Swift
source, signing material, or TestFlight build yet.

## Product split

iOS will use two App Store products built from one source codebase:

| Storefront | Product | Bundle ID | Price |
|---|---|---|---|
| Mainland China | 指点一下 | `com.pointa.app.cn` | Free |
| Outside mainland China | pointa: remote help | `com.pointa.app.global` | US$4.99 paid up front |

The products need separate App IDs, provisioning profiles, App Store Connect
records, and regional availability. Distribution material stays outside this
repository.

## First milestone

The first milestone is a time-boxed ReplayKit feasibility spike, not a full iOS
port:

1. Create a Broadcast Upload Extension on a physical device.
2. Send low-frame-rate screen frames through App Group IPC.
3. Connect the containing app to WebRTC and the existing signaling protocol.
4. Verify two-way voice and helper-side guidance.
5. Record latency, battery, thermal behavior, and foreground constraints.
6. Document what the learner can and cannot see while remaining in another app.

Do not promise feature parity with Android. A normal iOS app cannot reproduce
Android's system-wide, non-touchable overlay model.

## Planned layout after the spike

These directories are plans, not existing implementation:

```text
ios/
├── Pointa.xcodeproj
├── Pointa/             containing app
├── PointaBroadcast/    ReplayKit broadcast extension
└── PointaTests/        deterministic state and protocol tests
```

Domestic and overseas variants should use separate schemes or targets rather
than forked source trees.

## Collaboration boundary

- Start on `spike/ios-replaykit` or a focused feature branch.
- Open a draft pull request against `dev`.
- Use a personal development certificate for local device builds.
- Never commit distribution private keys, provisioning profiles, or store
  credentials.
- Add physical-device evidence before claiming that ReplayKit or WebRTC works.
- The prepared Fastlane TestFlight lane cannot run until a real Xcode project
  and workspace or project are added.

See [iOS research](../docs/IOS.md), [platform strategy](../docs/PLATFORMS.md),
and [collaboration rules](../docs/COLLABORATION.md).

