# HarmonyOS feasibility plan

See [MEDIA-INTEROP.md](MEDIA-INTEROP.md) for the cross-platform media contract
and native WebRTC bridge requirements.

This document records the current technical direction and evidence gates. It is
not proof that the HarmonyOS client works on a physical device.

## Confirmed platform APIs

The OpenHarmony documentation confirms two building blocks:

- `@kit.NetworkKit` provides a WebSocket client with open, message, close, and
  error callbacks. This is used by the scaffold.
- `@kit.MediaKit` provides `AVScreenCaptureRecorder` from API 12. It records the
  main screen plus optional microphone audio to a file and displays the system
  screen-capture privacy UI.

The current OpenHarmony documentation tree does not expose a native
PeerConnection/WebRTC API. A WebRTC client therefore needs a separately
reviewed native library or platform adaptation.

References:

- [OpenHarmony WebSocket guide](https://github.com/openharmony/docs/blob/master/en/application-dev/network/websocket-connection.md)
- [OpenHarmony AVScreenCaptureRecorder guide](https://github.com/openharmony/docs/blob/master/en/application-dev/media/media/using-avscreencapture-ArkTs.md)
- [OHRTC trial SDK](https://github.com/sdmobile-studio/webrtc-harmonyOS)

## Current implementation slices

1. Stage-model DevEco project under `harmony/`.
2. ArkTS signaling client for the existing protocol version 1.
3. Pure protocol validation for room IDs, server messages, points, and strokes.
4. Screen-capture probe that records a local MP4 for permission and lifecycle
   testing.
5. Bun tests for deterministic protocol logic and live interoperability with
   the repository's signaling server.

## WebRTC decision gate

Do not add the first discovered third-party SDK directly to production. Evaluate
candidates against:

- executable support for HarmonyOS API 15 or newer;
- screen-share and microphone source support, not only camera;
- Android/browser interoperability with the existing protocol;
- H.264 or VP8 encoding support and TURN/STUN behavior;
- license compatibility with the MIT project and AppGallery distribution;
- active maintenance, reproducible build instructions, and security updates;
- binary size and ABI coverage for target devices.

The public OHRTC project currently describes itself as a trial version that must
not be used in production. The `ohos_webrtc` route requires a separate native
library build and is not yet part of this repository.

## Device evidence template

Record the following for each test:

```text
Device:
HarmonyOS version:
App version:
Signaling result:
System capture consent:
Microphone permission:
Capture duration:
System stop control:
Incoming call behavior:
Background/foreground behavior:
Observed privacy indicator:
Known failure:
Logs or screenshot references:
```

## Milestones

1. **Scaffold and protocol:** complete when tests pass and DevEco opens the
   project.
2. **Capture probe:** complete when a physical device records and stops a local
   MP4 under the correct system consent behavior.
3. **Media transport spike:** choose and build a WebRTC library, then exchange a
   screen stream with Android.
4. **Annotation and voice:** add DataChannel annotations, two-way audio, and
   reconnect semantics.
5. **AppGallery readiness:** package identity, privacy disclosures, APP filing,
   device matrix, and review material.

The project must not call the HarmonyOS version usable until milestone 3 and the
device evidence are complete.
