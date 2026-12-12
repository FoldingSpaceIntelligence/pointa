# Cross-platform media interoperability plan

Status: **first standards-based media-path implementation in progress**.
Android remains the reference client. iOS now has a native WebRTC session and
ReplayKit frame bridge. HarmonyOS now has an ArkWeb WebRTC session that uses the
system screen-capture consent flow. Physical-device interoperability remains an
open release gate.

## Decision

Keep the existing six-digit WebSocket signaling service and use the same
standards-based WebRTC session on every client:

- WebSocket over TLS for pairing and SDP/ICE exchange;
- ICE with STUN and TURN;
- DTLS-SRTP for encrypted media;
- H.264 Constrained Baseline as the primary screen codec and VP8 as fallback;
- Opus for voice;
- one ordered, reliable `annotations` DataChannel;
- normalized `[0,1]` annotation coordinates with a three-second TTL.

Do not route screen content through the pairing server. The server only forwards
signaling messages.

The four cross-platform role combinations therefore share one media contract:
Android ↔ Android, Android ↔ iOS, iOS ↔ iOS, and iOS ↔ HarmonyOS. HarmonyOS
still needs a production-capable native WebRTC bridge before the matrix can be
tested.

## Client architecture

Use the same conceptual layers in each native client:

```text
Room UI
  └─ SessionController
      ├─ SignalingTransport
      ├─ MediaTransport
      │   ├─ VideoCaptureAdapter
      │   ├─ MicrophoneAdapter
      │   ├─ PeerConnection
      │   └─ VideoRenderer
      └─ AnnotationChannel
```

Platform UI remains native. The protocol, SDP/ICE behavior, annotation payloads,
capability names, and test vectors are shared contracts.

## Session sequence

The learner remains the offerer and the helper remains the answerer, matching
the current Android implementation.

1. Learner sends `register`; server returns a six-digit room code.
2. Helper sends `join`; both receive `paired`.
3. Both clients send a capability message through the existing `signal`
   envelope.
4. Learner creates the screen video track, microphone track, and `annotations`
   DataChannel.
5. Learner creates an SDP offer and sends it as `kind: "offer"`.
6. Helper sets the remote offer, adds its microphone, creates an answer, and
   sends `kind: "answer"`.
7. Both sides trickle ICE candidates as `kind: "candidate"`.
8. When the DataChannel opens, the learner sends one `surface` message with
   source width, height, and rotation.
9. Point and stroke messages use normalized coordinates and disappear after at
   most three seconds.

Capabilities travel inside the existing signal envelope, so the signaling
server does not need to understand codecs:

```json
{
  "type": "signal",
  "data": {
    "kind": "capabilities",
    "protocol": 1,
    "platform": "ios",
    "capture": "replaykit-broadcast",
    "videoCodecs": ["h264", "vp8"],
    "audioCodecs": ["opus"]
  }
}
```

## Media profile

Use an initial conservative profile:

| Item | Initial value |
|---|---|
| Screen resolution | 1280×720 default, 1920-pixel maximum edge |
| Frame rate | 10–15 fps |
| Video bitrate | 2–4 Mbps adaptive |
| Video codec | H.264 packetization-mode=1, profile-level-id=42e01f |
| Video fallback | VP8 |
| Voice codec | Opus, 48 kHz |
| DataChannel | ordered, reliable, `annotations` |
| ICE policy | trickle ICE, TURN over TLS 443 fallback |

Text remains readable at 720p. Higher frame rates are unnecessary for pointing
and increase battery and thermal cost.

Do not rely on SDP string rewriting. Configure codec preferences through the
platform WebRTC API and always retain a common fallback codec.

## Annotation contract

Add a small versioned envelope before shipping cross-platform annotations:

```json
{ "v": 1, "type": "surface", "width": 1080, "height": 2340, "rotation": 0 }
{ "v": 1, "type": "point", "id": "p-1", "x": 0.51, "y": 0.32, "ttl": 3000 }
{ "v": 1, "type": "stroke", "id": "s-1", "points": [[0.1, 0.2]], "width": 7, "ttl": 3000 }
```

Surface metadata lets each receiver map normalized coordinates through the same
aspect-fit rectangle used to render video. Existing unversioned messages should
remain accepted during the first migration.

## Relay and recovery

- Fetch `/ice` before creating the peer connection.
- Use ephemeral TURN credentials rather than a static password in client code.
- Prefer `turns:443` where UDP is blocked.
- Buffer remote candidates until the remote description is set.
- A signaling WebSocket failure must not close an already connected
  PeerConnection.
- V1 reconnects by ending the room and creating a new six-digit code.
- Add ICE restart only after the four-platform matrix has a stable baseline.

Expose selected candidate type and relay usage in redacted diagnostics:

```text
selected path: host | srflx | relay
selected codec: H264 | VP8
rtt, packets lost, frames decoded, frame width/height
DataChannel open state
```

Never log screen frames, full SDP bodies, room codes, TURN credentials, or IP
addresses in production.

## iOS implementation

Use a current, pinned WebRTC binary built from official WebRTC source. The
community distribution `stasel/WebRTC` 159.0.0 currently provides iOS 15+
Swift Package Manager binaries with H.264, VP8, audio, and DataChannel APIs.

Implemented in this repository:

- audio track and screen video source;
- learner offer / teacher answer state machine;
- `/ice` loading, SDP and candidate forwarding;
- `annotations` DataChannel;
- remote video rendering and aspect-fit point coordinates;
- a lightweight Broadcast Upload Extension that publishes compressed frames
  through the App Group.

The JPEG App Group handoff is a feasibility implementation. A production
version should measure and probably replace it with a bounded Unix socket or
shared-memory ring.

System-wide capture requires ReplayKit:


1. Add a Broadcast Upload Extension.
2. Put the containing app and extension in one App Group.
3. Keep the extension lightweight: receive ReplayKit sample buffers and pass
   compressed frames plus audio through App Group IPC.
4. Keep the PeerConnection, WebRTC encoding, voice, DataChannel, and rendering
   in the containing app.
5. Keep an active audio session and the required audio background mode so the
   containing app can continue the call while the user changes apps.

Do not put the entire WebRTC stack in the Broadcast Upload Extension. Extension
process memory and lifecycle are constrained; a WebSocket/RTMP-style uploader
inside the extension is technically possible, but a full peer connection is a
higher-risk design that needs separate measured evidence.

LiveKit's open-source Swift broadcast implementation is a useful reference for
the App Group socket and sample handoff architecture. Do not adopt the LiveKit
server dependency solely for capture; the repository's custom signaling and
HarmonyOS requirements remain the system boundary.

### iOS experience limit

Android can draw a non-touchable overlay over other apps. A normal App Store app
cannot reproduce that globally, even when the overlay only draws and never
accepts touches.

### Meeting-style shared-screen annotation

Video conferencing products do not normally inject marks into the operating
system or the application being shared. They use this pipeline:

```text
original app pixels
  → system/app screen capture
  → video frame copy
  → conference compositor
  → remote annotation vectors rendered on the copy
  → composited video displayed inside the meeting
```

The annotation is an independent vector layer. It never reaches the original
application and cannot change that application's pixels. Everyone sees it only
inside the meeting's own video surface.

On the sharer's phone this means:

- the meeting can continue sharing screen while the learner is in another app;
- remote marks can update continuously over the captured video;
- the sharer normally sees those marks in the meeting window or its Picture in
  Picture preview;
- the sharer does not get a system-wide transparent layer over the target app;
- Picture in Picture normally displays content but does not provide a large
  interactive annotation canvas.

pointa can reproduce this legally and consistently:

1. Learner captures the screen and sends video as usual.
2. The helper draws on the received video and sends normalized annotation
   vectors over the DataChannel.
3. Both clients render the vectors over their own video surface.
4. The learner's fallback view is a composited PiP/float pointer lens or an
   in-app screen preview.

That produces a conference-style "shared view with marking". It is different
from an Android-style system overlay, but it is a real product experience rather
than a promise of unavailable permissions.

The restriction is enforced at the window compositor boundary:

- `RPBroadcastSampleHandler` receives screen samples but has no API for drawing
  into the captured app's window;
- Broadcast Upload Extensions cannot present arbitrary windows over other apps;
- Picture in Picture is a system-owned video window with its own size, controls,
  and lifecycle, not a transparent full-screen canvas;
- Live Activities, Dynamic Island, notifications, keyboards, and Share
  Extensions cannot provide a full-screen pointer layer;
- accessibility and private window APIs are not a legal App Store route.

An enterprise certificate, MDM supervision, or a jailbreak does not create a
public App Store API for this capability. Private APIs and overlay tricks must
not be treated as a product fallback.

The communication path still works. The product must choose and test an
experience fallback:

- **PiP pointer lens:** composite the latest captured frame and the helper's
  marks into a small custom Picture in Picture video. The learner can keep using
  another app and see a floating "pointing lens" near the general target area.
  It is not a full-screen transparent overlay, and user movement may be needed.
- voice plus structured pointer language;
- helper-side markup plus an audible instruction;
- in-app review mode where the learner returns to pointa to see visual marks;
- a future documented system capability, only after Apple provides and approves
  it.

The first iOS overlay experiment should therefore produce two modes:

1. **In-app overlay:** exact coordinate mapping and rich drawing inside pointa.
2. **PiP pointer lens:** custom `AVPictureInPictureController` content backed by
   an `AVSampleBufferDisplayLayer`, fed by ReplayKit frames and DataChannel
   annotations.

Do not claim visual parity with Android before real-device evidence exists.

## HarmonyOS implementation

The native `OH_AVScreenCapture` API can provide an original RGBA stream through
`OH_AVScreenCapture_AcquireVideoBuffer`, and microphone PCM through
`OH_AVScreenCapture_AcquireAudioBuffer`. This is sufficient to feed a native
WebRTC video source and audio device module.

Required bridge:

```text
OH_AVScreenCapture
  → RGBA NativeBuffer
  → I420/VideoFrame conversion
  → libwebrtc video track

OH_AVScreenCapture microphone PCM
  → libwebrtc custom AudioDeviceModule

libwebrtc PeerConnection
  → EGL/NativeImage renderer
  → DataChannel annotations
```

The current ArkTS `AVScreenCaptureRecorder` MP4 probe is only a permission and
lifecycle spike. It does not provide the raw frames needed by WebRTC.

The current HarmonyOS interoperability implementation instead runs a standards
WebRTC client in ArkWeb:

- `RTCPeerConnection` and `RTCRtpSender` come from the system web engine;
- `getDisplayMedia` triggers `onScreenCaptureRequest`, which the HAP grants as
  `HOME_SCREEN` after explicit user confirmation;
- `getUserMedia` supplies the microphone after web permission approval;
- signaling uses the existing JSON protocol;
- annotations use the same ordered `annotations` DataChannel.

This path avoids shipping a native libwebrtc binary for the first real
cross-platform test. It must be verified on a HarmonyOS NEXT phone, especially
for background continuity and whether screen capture keeps working after the
web view leaves the foreground.

### HarmonyOS pointer-layer feasibility

The normal phone global-overlay API is not available to ordinary applications:

- `window.WindowType.TYPE_FLOAT` requires
  `ohos.permission.SYSTEM_FLOAT_WINDOW`;
- the permission is `system_basic` and restricted;
- current Huawei documentation permits its multi-party-call and screen-sharing
  use only for PC/2-in-1 applications;
- the same documentation directs other devices to Picture in Picture;
- declaring the permission without an AppGallery-issued ACL permission
  certificate can make the HAP fail installation.

`Window.setWindowTouchable(false)` can make an already-authorized floating window
pass touches through, but it does not grant permission to create a global
phone overlay.

API 26 adds the system-managed `floatView` and `floatingBall` surfaces for
phone, tablet, and 2-in-1 devices. A float view supports a custom page and can
remain above other applications, but it is a constrained small window with
system-managed rounded-rectangle or horizontal-bar templates, not a transparent
full-screen canvas.

The usable phone experiments are:

1. Request the restricted `ohos.permission.FLOAT_VIEW` through a sideload ACL
   profile for a prototype.
2. Create a small float view showing a directional pointer or a cropped
   magnified target region.
3. For AppGallery release, obtain the required AGC permission certificate and
   document the approved use case.
4. On devices without float-view support, use a PiP window with a custom
   `XComponent` pointer lens.

This can provide a high-quality "指点镜" but does not prove that a transparent
full-screen annotation surface will be approved on HarmonyOS phones. Test on a
HarmonyOS 6/API 26 device before committing the product experience.

### HarmonyOS WebRTC library decision

- The OHRTC project describes itself as a trial version for evaluation and says
  it must not be used in production. Reject it for release.
- The YuanChu adaptation of current official WebRTC source is GPL-3.0. Treat it
  as a technical reference unless legal review explicitly accepts the licensing
  and distribution consequences for an MIT repository and AppGallery build.
- The production route is a version-pinned, reproducible native libwebrtc build
  for HarmonyOS arm64, with a thin NAPI bridge covering PeerConnection, video
  tracks, audio device input/output, rendering, and DataChannel.
- If that port is too costly, choose a commercially licensed cross-platform
  WebRTC SDK that explicitly supports HarmonyOS screen capture and Android/iOS
  interoperability.

The first Harmony milestone must prove all of the following on a HarmonyOS
Next device:

1. system screen consent;
2. raw RGBA frame acquisition;
3. conversion to I420 without unacceptable CPU cost;
4. microphone PCM capture;
5. H.264 negotiation and DataChannel with a browser reference client.

## Validation matrix

Communication is considered supported only after these physical-device cases
pass in both learner/helper roles:

| Learner | Helper | Screen | Voice | DataChannel | Experience evidence |
|---|---|---|---|---|---|
| Android | Android | Required | Required | Required | Existing baseline |
| Android | iOS | Required | Required | Required | Pending |
| iOS | Android | Required | Required | Required | Pending |
| iOS | iOS | Required | Required | Required | In-app fallback required |
| iOS | HarmonyOS | Required | Required | Required | Blocked on native bridge |
| HarmonyOS | iOS | Required | Required | Required | Blocked on native bridge |
| Android | HarmonyOS | Required | Required | Required | Blocked on native bridge |
| HarmonyOS | Android | Required | Required | Required | Blocked on native bridge |
| HarmonyOS | HarmonyOS | Required | Required | Required | Blocked on native bridge |

Each run must use two networks: same LAN and different NATs with TURN forced.
Also test packet loss, background/foreground transitions, incoming calls,
rotation, and reconnect behavior.

## Delivery order

1. Freeze protocol v1 with shared JSON fixtures and annotation envelopes.
2. Add the pinned iOS WebRTC transport and browser reference interoperability.
3. Add iOS Broadcast Upload Extension and App Group frame transport.
4. Turn the Harmony raw-frame and microphone probe into a native bridge spike.
5. Complete the physical-device matrix.
6. Add adaptive bitrate, ICE restart, diagnostics, and release hardening.
