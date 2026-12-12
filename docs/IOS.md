# iOS product and technical research

See [MEDIA-INTEROP.md](MEDIA-INTEROP.md) for the cross-platform WebRTC,
ReplayKit, HarmonyOS bridge, codec, and validation design.

## Summary

iOS should not be treated as a line-by-line port of the Android overlay experience. Android can draw a non-touchable annotation layer above other apps with `TYPE_APPLICATION_OVERLAY`. iOS does not provide the same cross-app overlay capability for a normal App Store app.

The iOS product therefore needs a different interaction loop. The first goal is a trustworthy technical proof of concept, not a promise of parity.

## Product split

iOS will ship as two separate App Store products:

| Storefront | Product name | Bundle ID | Business model |
|---|---|---|---|
| Mainland China | 指点一下 | `com.pointa.app.cn` | Free |
| Outside mainland China | pointa | `com.pointa.app.global` | Paid up front |

The two listings need separate App IDs, provisioning profiles, App Store
Connect records, product metadata, and regional availability. They can share
the company's Apple Distribution certificate and the same source codebase. See
[PLATFORMS.md](PLATFORMS.md) for the complete platform matrix.

The overseas `pointa` listing is a one-time paid download. The base product
should not depend on a second in-app purchase to unlock its advertised core
features. Any later relay or hosting plan must be priced transparently and
must follow the App Review rules in force at that time.

## What iOS can provide

- ReplayKit Broadcast Upload Extension for screen frames.
- App Group storage for coordination with the containing app.
- WebRTC for screen frames, voice, and annotation messages.
- Voice conversation while the helper is connected.
- In-app screen review and markup when both people are inside the pointa app.
- Separate App Store pricing and regional availability for the free domestic
  and paid overseas listings.

## What iOS will not copy directly

- A system-wide non-touchable drawing layer over every app.
- Remote tap or text injection.
- An invisible or always-on recording indicator.
- Background behavior that App Review or iOS permissions do not allow.

## Candidate interaction models

### A. Voice plus helper-side pointer language

The learner shares their screen through ReplayKit. The helper sees the screen and describes the target using a structured pointer overlay on the helper's device, while both continue speaking.

Benefits:

- Respects iOS foreground and extension constraints.
- Simpler review story.
- Useful even when visual annotations cannot appear on the learner's display.

Limits:

- The learner must translate the helper's pointer into action themselves.
- Less direct than Android.

### B. Guided in-app mode

The learner switches to a dedicated in-app guide view. The helper can mark up the streamed screen, and the learner sees the marks within pointa.

Benefits:

- Full visual pointing is possible.
- Easier privacy explanation.

Limits:

- Does not work while the learner remains inside another app.

### C. Broadcast extension with constrained assistive overlay

Investigate whether iOS offers any documented, review-safe way to present an assistive indicator while broadcasting. Do not assume Picture-in-Picture, Live Activities, or extension overlays can be used for arbitrary cross-app annotation until verified on supported iOS versions.

## Technical spike

1. Create a Broadcast Upload Extension that emits low-frame-rate JPEG or VideoToolbox frames.
2. Send frames through App Group IPC to a WebRTC sender in the containing app.
3. Verify battery, thermal behavior, and latency at 720p/10fps and 1080p/10fps.
4. Connect to the existing signaling protocol where possible.
5. Measure whether the learner can keep using a target app while broadcasting.
6. Document exactly what the learner sees when pointa is not in the foreground.

## Commercial model

The mainland-China `指点一下` edition is free. The overseas `pointa` edition is
a paid app with a one-time upfront purchase.

- Do not mix a free listing and a paid listing through regional pricing of one
  App Store record; use the two Bundle IDs above.
- Keep core remote-help functionality available after the upfront purchase.
- If a hosted relay plan is introduced later, make its ongoing cost and limits
  transparent.

Do not gate basic safety or privacy information behind payment. Do not bypass Apple's in-app purchase rules for digital features.

## Release gate

The iOS proof of concept is complete only when:

- A physical device can broadcast a screen through ReplayKit.
- A second device receives the stream with acceptable latency.
- Voice works in both directions.
- The interaction remains understandable when the learner is in another app.
- Privacy indicators and system behavior are documented.
- App Review risk has been reviewed against current Apple guidelines.
