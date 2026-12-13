# HarmonyOS feasibility client

Status: **in active feasibility development, not ready for distribution**.

The repository now contains a DevEco Studio project skeleton, the shared
six-digit signaling flow, a local screen-capture probe, and protocol tests. It
does not yet contain a working WebRTC media path or a production-ready app.

## Product identity

| Market | Product | Package name | Price |
|---|---|---|---|
| Mainland China | 指点一下 | `com.pointa.app.hos` | Free |

The package name must remain distinct from the Android package. APP filing and
AppGallery review are still release gates.

## What exists

```text
harmony/
├── AppScope/                  application identity and icon
├── entry/                     ArkTS stage-model application
│   └── src/main/ets/
│       ├── capture/           AVScreenCaptureRecorder probe
│       ├── protocol/          tested signaling and annotation parsing
│       ├── signaling/         WebSocket client
│       ├── pages/             room-code and capture test UI
│       └── entryability/      app lifecycle
└── protocol/                  Bun tests for pure protocol logic
```

Implemented feasibility slices:

- connect to the existing WebSocket signaling service;
- request or join a six-digit room;
- parse registered, paired, signal, peer-left, expired, and error messages;
- validate normalized point and stroke annotations;
- exercise register, join, pairing, and SDP forwarding against the real
  reference signaling server;
- request HarmonyOS system screen-capture consent;
- record a local H.264/AAC MP4 probe for device validation.
- calculate pointer-lens focus regions and normalized annotation mapping;
- exercise a draggable, resizable ArkUI pointer-lens lab inside the app.
- run a standard WebRTC session inside ArkWeb with `RTCPeerConnection`,
  microphone, system screen-capture consent, and an `annotations` DataChannel;

Not implemented:

- production background screen sharing while the HAP is outside the foreground;
- native WebRTC transport as a replacement for the ArkWeb feasibility path;
- voice streaming through the app;
- annotation overlay while using another app;
- Picture in Picture or system float-view integration for the pointer lens;
- AppGallery signing setup in the local project;
- a physical-device evidence run;
- store submission or public distribution.

## Local toolchain

The project can be built with DevEco Studio or Huawei Command Line Tools
26.0.1, which bundles the HarmonyOS 26.0.1 SDK. The project remains compatible
with API 15 devices.

Check the local toolchain:

```bash
./scripts/check-toolchain.sh
```

Protocol tests do not require the HarmonyOS SDK:

```bash
cd harmony/protocol
bun test
```

Build with the command-line tools:

```bash
export DEVECO_SDK_HOME=/path/to/command-line-tools/sdk
export PATH="/path/to/command-line-tools/bin:$PATH"

ohpm install --all
hvigorw assembleHap --mode module \
  -p product=default \
  -p module=entry@default \
  -p buildMode=debug \
  --no-daemon
```

Public builds must not embed a signaling endpoint. Official test and release
builds generate the encoded endpoint before compiling:

```bash
POINTAT_SERVER_URL='wss://<private-endpoint>' \
  node scripts/generate-server-config.mjs

# Build here, then restore the checked-in empty value.
node scripts/generate-server-config.mjs --clear
```

Sign the resulting HAP with the Huawei release certificate and profile. Keep
the keystore, profile, password, and signed HAP outside Git.

Do not commit `.p12`, `.cer`, `.p7b`, passwords, HAP files, or store
credentials.

## Release artifact

Build the current unsigned developer HAP:

```bash
./scripts/package-release.sh
```

The output is `dist/pointa-harmony-<version>-unsigned.hap` with a matching
`.sha256` file. GitHub Releases publish this artifact together with the Android
APK. It is suitable for inspection and developer signing, but it is not directly
installable on a retail HarmonyOS phone. A developer must sign it with their
Huawei developer certificate and a provisioning profile for the target device
before running:

```bash
hdc install pointa-harmony-<version>-signed.hap
```

## First device gate

The first device run is successful only if:

1. The app launches from a clean install.
2. The signaling service returns a six-digit room code.
3. A second client can join the room.
4. HarmonyOS shows its system screen-capture privacy UI.
5. The probe records a local MP4 and stops cleanly from both the app and the
   system capsule.
6. Microphone permission behavior is recorded.
7. The device model, OS version, and logs are added to the evidence note.

The WebRTC path remains blocked until a library strategy passes license,
maintenance, and physical-device review. See [HarmonyOS plan](../docs/HARMONY.md).

## Collaboration

- Start from `spike/harmony-capture` or a focused feature branch.
- Open a draft pull request against `dev`.
- Keep media experiments separate from the tested room protocol layer.
- Never add production signaling URLs or TURN credentials to source.
- Do not claim AppGallery availability before filing and review.

See [platform strategy](../docs/PLATFORMS.md), [store notes](../docs/STORE.md),
and [collaboration rules](../docs/COLLABORATION.md).
