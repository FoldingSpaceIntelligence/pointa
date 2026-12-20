# Platform strategy

This document is the source of truth for product identity, platform scope, and
the boundary between shared behavior and native implementation.

## Product goal

Ship one coherent product on three platforms:

- Android;
- iOS;
- HarmonyOS.

The mainland-China editions are free. The overseas iOS and Google Play
editions are paid downloads. The interaction can differ by platform, but the
safety promise must not:

- pointing only, never remote control;
- no account-based surveillance;
- no screen recording or cloud history;
- marks disappear after three seconds;
- the learner remains in control and can end screen sharing at any time.

## Release matrix

The variants below are planned product identities, not proof that every store
listing already exists.

| Platform | Market | Working name | Identifier | Price | Status |
|---|---|---|---|---|---|
| Android | Mainland China | 指点一下 | `com.pointa.app` | Free | Current reference client |
| Android | Google Play / overseas | pointa | `com.pointa.app.global` | US$4.99 paid up front | Draft listing, declarations, merchant agreement, and 173-region availability complete; versionCode 19 internal-testing AAB uploaded |
| iOS | Mainland China | 指点一下 | `com.pointa.app.cn` | Free | Free price and China-only availability set; no build |
| iOS | Overseas App Store | pointa: remote help | `com.pointa.app.global` | US$4.99 paid up front | Price, listing, privacy, and 174-region availability set; no build |
| HarmonyOS | Mainland China | 指点一下 | `com.pointa.app.hos` | Free | DevEco scaffold, signaling, and capture probe in progress; WebRTC pending |

Android and iOS may use related identifiers because the stores are separate
ecosystems. The market variants still need separate build configurations,
listing records, signing profiles where required, and release evidence.

Apple's global `pointa` listing name was already in use, so the overseas App
Store listing currently uses `pointa: remote help`. The in-app brand remains
`pointa`.

Do not use the legacy `com.pointat.app` identifier for any new listing.

## Monorepo layout

The repository stays together so protocol changes, client implementations,
test vectors, public documentation, and release tooling can be reviewed
together.

```text
android/        current Kotlin/XML client
ios/            native Swift client (in validation)
harmony/        HarmonyOS feasibility scaffold and capture/protocol spike
server/         signaling reference service
website/        public project site
docs/           protocol, platform, contribution, and release documentation
infra/          public self-host examples; never production credentials
```

Platform directories own native source. Shared behavior is specified in
Markdown and enforced by tests; do not create a shared framework merely to
avoid two small files.

## One product, native clients

Do not force one UI framework across all platforms. Screen capture, overlays,
permissions, lifecycle, background execution, and store review rules are too
different. The product should align at the contract and behavior level:

- six-digit, single-use room codes;
- room lifetime and error semantics;
- SDP/ICE forwarding messages;
- ICE configuration retrieval;
- annotation message format;
- normalized `[0,1]` coordinates;
- three-second annotation TTL;
- explicit screen-sharing consent;
- no remote input injection;
- redacted diagnostics.

The canonical protocol is [PROTOCOL.md](PROTOCOL.md). A protocol change is a
cross-platform change even when only one client is implemented.

Prefer native UI and WebRTC integration:

- Android: Kotlin, XML Views, MediaProjection, Android WebRTC;
- iOS: Swift, ReplayKit, platform WebRTC, App Store-specific configuration;
- HarmonyOS: ArkTS/ArkUI and a verified HarmonyOS WebRTC/screen-capture path.

Kotlin Multiplatform may be evaluated for protocol parsing, state machines, or
test vectors after the same logic has been implemented twice. Do not use it to
share platform UI or to hide unimplemented functionality behind a common shell.

## Platform plans

### Android

Android is the reference implementation for the current remote-help flow. It is
also the source of evidence for screen-sharing consent, overlay behavior, TURN
fallback, and vendor compatibility.

Planned variants:

- domestic: `com.pointa.app`, free distribution;
- global: `com.pointa.app.global`, paid Google Play distribution.

Release work should prioritize:

1. bilingual resources and accessibility;
2. physical-device coverage;
3. deterministic release signing and checksums;
4. Play policy and store metadata for the paid variant;
5. keeping the source build free of private service defaults.

### iOS

iOS needs a different interaction model. A normal App Store app cannot draw a
non-touchable overlay above arbitrary apps the way Android can.

A native Swift prototype now exists (see `ios/README.md`), including a ReplayKit
Broadcast Upload Extension prototype and a pointer lens. It still has open
physical-device defects and has not passed App Store validation. Do not claim
parity before those checks pass.

The two iOS listings share source and the company distribution certificate but
need separate App IDs, provisioning profiles, App Store Connect records, and
regional availability. As of 2026-12-11, two App Store Connect records exist;
builds and device validation remain pending.

### HarmonyOS

HarmonyOS is a separate native client with the domestic package
`com.pointa.app.hos`. The signing identity exists, but that does not imply a
working app or approval.

Before claiming store readiness, validate on HarmonyOS:

- screen capture and the visible system consent model;
- microphone capture and playback;
- background/foreground behavior;
- WebRTC transport compatibility;
- AppGallery policy and privacy declarations.

Use ArkTS/ArkUI for the native surface unless the spike proves a better
supported option. Do not assume Android APIs or package names carry over.

## Shared capability ladder

Use this order to judge cross-platform progress. Do not compare raw UI parity.

### P0: Product contract

- room creation and joining;
- explicit learner consent;
- screen and voice transport;
- normalized annotation coordinates;
- three-second disappearance;
- end-session behavior;
- privacy wording and no remote control.

### P1: Platform experience

- platform-appropriate permission onboarding;
- reconnect and connection-state clarity;
- accessibility and large text;
- device-appropriate screen capture;
- clear fallback when cross-app annotation is unavailable.

### P2: Distribution

- regional build variants;
- store metadata and privacy disclosures;
- signing/provisioning;
- APP filing and platform review;
- release automation and rollback steps.

## Definition of done

A platform feature is complete only when:

1. The interaction works on physical hardware, not only an emulator or
   simulator.
2. The shared protocol or behavior is documented if it changed.
3. Automated tests cover deterministic logic.
4. The contributor records device, OS, network, and permission evidence.
5. Privacy and store-impacting behavior is reviewed.
6. No production endpoint, TURN credential, signing key, or store credential
   is committed.
7. Public status text says what is implemented and what is still research.

## Current sequence

1. Stabilize the shared contract and Android behavior.
2. Validate the iOS native prototype on physical devices, fix its launch blockers, and prepare the two App Store submissions.
3. Validate the Android domestic and Google Play variants, APP filing, and the first store listings.
4. Run the HarmonyOS capture and WebRTC feasibility spike in the native scaffold.
5. Maintain platform CI jobs and add code ownership when maintainers are ready.
6. Evaluate shared non-UI code only after duplication is measured.
