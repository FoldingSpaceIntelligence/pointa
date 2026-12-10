# Roadmap

This roadmap separates shipped work from planned work. Dates are intentions, not release promises.

## Now: v0.9.x release quality

- [x] Android screen sharing, voice, pointing, and three-second marks.
- [x] Six-digit pairing and self-hosted signaling service.
- [x] Public WSS and TURN path.
- [x] Correct annotation mapping across different aspect ratios.
- [x] Keep the official signaling endpoint in a GitHub Actions secret and encode it in release builds.
- [ ] Collect physical-device reports across Xiaomi, OPPO, vivo, Honor, Huawei, Samsung, and Google devices.
- [ ] Ship one official APK with the built-in service and optional custom-server override.
- [ ] Add a short first-run explanation for overlay permission and Android's system screen-sharing consent.

## Next: v0.10 bilingual and accessibility

- [ ] Move Android user-facing text into string resources.
- [ ] Add complete English and Simplified Chinese app resources.
- [ ] Follow the system language by default and allow a manual switch.
- [ ] Review font scaling, contrast, screen-reader labels, and touch targets.
- [ ] Replace ambiguous connection states with explicit connecting, reconnecting, waiting, and ended states.
- [ ] Add a vendor-specific troubleshooting page without cluttering the two main flows.
- [ ] Publish a privacy note that explains what the signaling server and TURN relay can see.

## Next: v1.0 trustworthy public release

- [ ] Produce a reproducible official APK with a secret-backed, runtime-decoded endpoint.
- [ ] Add a proper release signing process and checksum.
- [ ] Add Android instrumentation tests for pairing and overlay behavior.
- [ ] Verify TURN credentials can rotate without rebuilding the app.
- [ ] Add structured self-host verification commands.
- [ ] Document incident response and minimum server hardening.
- [ ] Decide whether anonymous usage metrics are ever appropriate. The default remains none.

## Research: iOS overseas edition

- [ ] Build a ReplayKit Broadcast Upload Extension proof of concept.
- [ ] Test whether the helper can inspect a shared screen while the learner stays in a target app.
- [ ] Design a voice-first and pointer-first interaction that respects iOS platform limits.
- [ ] Evaluate StoreKit 2 for a one-time purchase or subscription.
- [ ] Validate App Review requirements, privacy disclosures, and broadcast-extension behavior.
- [ ] Decide whether iOS is a separate product or a companion to Android.

See [IOS.md](IOS.md) for technical constraints.

## Community

- [ ] Add reproducible device-test templates.
- [ ] Add translated contributor guidance if there is demand.
- [ ] Mark beginner-friendly documentation and accessibility issues.
- [ ] Publish a short architecture walkthrough for new contributors.

## Explicit non-goals

- Remote tap or text injection.
- Covert screen recording.
- Account-based device surveillance.
- Cloud storage of screen content.
- Pretending the iOS experience is the same as Android.
