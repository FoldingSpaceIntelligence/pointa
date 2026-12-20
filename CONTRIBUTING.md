# Contributing to pointa

Thanks for helping make remote family support calmer and more humane.

The project is public, but production hosting, signing, store administration,
and personal data are private. Read [Open-source collaboration](docs/COLLABORATION.md)
before starting a substantial change. Platform identities and implementation
boundaries live in [Platform strategy](docs/PLATFORMS.md).

## Useful contributions

- Reproduce an issue on a physical device.
- Test screen sharing, microphone, overlay permission, or TURN fallback on a
  specific device vendor.
- Improve Chinese or English product copy.
- Audit accessibility, touch targets, font scaling, or privacy language.
- Improve signaling tests, protocol compatibility, or self-hosting docs.
- Work on the native iOS client and its physical-device validation without claiming App Store availability.
- Investigate HarmonyOS capture, permissions, and WebRTC support.

## Before opening an issue

- Search existing issues first.
- State the platform, app version, OS version, device model, and network type.
- Describe what the learner and helper each saw.
- Remove signaling URLs, TURN credentials, phone numbers, screen content, and
  other private service details.
- Report vulnerabilities through [SECURITY.md](SECURITY.md), not a public issue.

## Development setup

### Server

```bash
cd server
npm ci
npm test
npm start
```

### Android

```bash
cd android
./gradlew test assembleDebug
```

Requirements: JDK 17 and Android SDK API 36.

### Website

```bash
cd website
python3 -m http.server 4173
```

Then open `http://127.0.0.1:4173/`.

### iOS and HarmonyOS

The `ios/` directory contains a native Swift prototype (ReplayKit, voice, and a
pointer lens) that is still in physical-device validation and is not on the App
Store. `harmony/` contains a DevEco project scaffold, tested signaling protocol
logic, and a local screen-capture probe, but it is not a usable remote-help
client yet. Contributions must include physical-device evidence in a draft pull
request against `dev`. Follow the platform plans in
[PLATFORMS.md](docs/PLATFORMS.md), [HARMONY.md](docs/HARMONY.md), and the
platform readmes.

## Branch and pull-request flow

1. Create a feature branch from `dev`.
2. Keep the pull request focused on one problem.
3. Open it against `dev`, not `main`.
4. Fill every applicable section of the pull-request template.
5. Add or update tests when behavior changes.
6. Update shared protocol or platform documentation when behavior changes.
7. Rebase on current `origin/dev`; do not add merge commits.
8. Obtain maintainer review before squash merge.

Use `feat/<area>-<topic>`, `fix/<area>-<topic>`, `docs/<topic>`, or
`spike/<platform>-<topic>` naming. Do not push directly to `main` or `dev`.

## Development standards

- Put user-facing Android strings in resources.
- Test deterministic state and protocol logic.
- Include physical-device evidence for capture, microphone, permissions, and
  overlay behavior.
- Keep WebRTC, screen capture, and UI native to each platform.
- Treat changes to [PROTOCOL.md](docs/PROTOCOL.md) as cross-platform changes.
- Keep logs free of screen content, credentials, phone numbers, and private
  deployment details.
- Do not commit production endpoints, TURN credentials, signing keys, APKs,
  provisioning profiles, or store-account material.

See [COLLABORATION.md](docs/COLLABORATION.md) for the complete test and review
bar.

## Product constraints

pointa intentionally avoids remote control. Do not add accessibility-service
tapping, automated input injection, invisible recording, or account-based
cloud history without a public design discussion. Do not describe in-validation
iOS or feasibility-stage HarmonyOS work as shipped.

## License

By contributing, you agree that your contribution is licensed under the
repository's MIT license.
