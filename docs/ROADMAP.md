# Roadmap

This roadmap separates shipped work from planned work. Dates are intentions, not release promises.

> **Status note (2026-12-20):** the latest release is v1.0.2, and the v1.0.2 tag predates the `main` release-branch policy. For current state see README.md, ios/README.md, and the open GitHub issues.

## Now: Android release quality

- [x] Android screen sharing, voice, pointing, and three-second marks.
- [x] Six-digit pairing and self-hosted signaling service.
- [x] Public WSS and TURN path.
- [x] Correct annotation mapping across different aspect ratios.
- [x] Keep the official signaling endpoint in a GitHub Actions secret and encode it in release builds.
- [x] Ship one official APK with the built-in service and optional custom-server override.
- [ ] Collect physical-device reports across Xiaomi, OPPO, vivo, Honor, Huawei, Samsung, and Google devices.
- [ ] Add a short first-run explanation for overlay permission and Android's system screen-sharing consent.

## Next: bilingual and accessibility

- [ ] Move Android user-facing text into string resources.
- [ ] Add complete English and Simplified Chinese app resources.
- [ ] Follow the system language by default and allow a manual switch.
- [ ] Review font scaling, contrast, screen-reader labels, and touch targets.
- [ ] Replace ambiguous connection states with explicit connecting, reconnecting, waiting, and ended states.
- [ ] Add a vendor-specific troubleshooting page without cluttering the two main flows.
- [ ] Publish a privacy note that explains what the signaling server and TURN relay can see.

## Next: trustworthy public release

- [ ] Verify the official APK build is reproducible from a clean environment.
- [ ] Add a proper release signing process and checksum.
- [ ] Split Android domestic and Google Play build variants by application ID.
- [ ] Add Android instrumentation tests for pairing and overlay behavior.
- [ ] Verify TURN credentials can rotate without rebuilding the app.
- [ ] Add structured self-host verification commands.
- [ ] Document incident response and minimum server hardening.
- [ ] Decide whether anonymous usage metrics are ever appropriate. The default remains none.

## In progress: iOS editions

- [x] Build a ReplayKit Broadcast Upload Extension proof of concept.
- [ ] Test whether the helper can inspect a shared screen while the learner stays in a target app.
- [ ] Design a voice-first and pointer-first interaction that respects iOS platform limits.
- [x] Decide on two iOS products: free `指点一下` in mainland China and paid-up-front `pointa` overseas.
- [x] Implement separate build configurations for `com.pointa.app.cn` and `com.pointa.app.global`.
- [x] Prepare separate regional App Store Connect records (as of 2026-12-11; no builds uploaded yet).
- [ ] Prepare provisioning profiles and upload builds for both App Store Connect records.
- [ ] Resolve the open iOS launch blockers tracked in GitHub issues #13, #17, #19, #21, and #22.
- [ ] Validate App Review requirements, privacy disclosures, and broadcast-extension behavior.

See [IOS.md](IOS.md) for technical constraints.

## Next: HarmonyOS feasibility

- [x] Add a DevEco project scaffold and tested signaling protocol layer.
- [ ] Validate screen capture, microphone, and visible consent behavior on physical HarmonyOS devices.
- [ ] Verify a supported WebRTC transport path and background behavior.
- [ ] Select and validate a WebRTC library or native adaptation.
- [ ] Add AppGallery privacy, permission, and release checks.

See [HARMONY.md](HARMONY.md) for current evidence and
[PLATFORMS.md](PLATFORMS.md) for the platform boundary and capability ladder.

## Community

- [x] Define open-source, platform-maintainer, and private-release responsibilities.
- [x] Add platform-aware pull-request and issue templates.
- [x] Publish the three-platform architecture and identity matrix.
- [ ] Enable branch protection, required checks, and squash/rebase-only linear history for `main` and `dev`.
- [ ] Create platform teams and `CODEOWNERS` when native directories land.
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
