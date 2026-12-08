# Contributing to pointat

Thanks for helping make remote family support calmer and more humane.

## Useful contributions

- Reproduce an issue on a physical Android device.
- Test screen sharing, microphone, overlay permission, or TURN fallback on a specific phone vendor.
- Improve Chinese or English product copy.
- Audit accessibility, touch targets, font scaling, or privacy language.
- Improve signaling tests, protocol documentation, or self-hosting.
- Review the iOS research plan without claiming an unimplemented feature is complete.

## Before opening an issue

- Search existing issues first.
- Include app version, Android version, phone model, and whether the network used Wi-Fi or mobile data.
- Describe what the learner and helper each saw.
- Remove signaling URLs, TURN credentials, phone numbers, and other private service details from logs and screenshots.
- Report vulnerabilities through the process in [SECURITY.md](SECURITY.md).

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

Requirements: JDK 17 and Android SDK API 35.

### Website

```bash
cd website
python3 -m http.server 4173
```

Then open `http://127.0.0.1:4173/`.

## Pull requests

Keep changes focused. A pull request should explain:

1. The user-visible or protocol problem.
2. What changed.
3. How it was tested.
4. Any remaining device or platform limitations.

Add or update tests when behavior changes. Do not commit private service addresses, TURN credentials, signing keys, APKs with private defaults, or production data.

## Product constraints

pointat intentionally avoids remote control. Do not add accessibility-service tapping, automated input injection, invisible recording, or account-based cloud history without a public design discussion.

## License

By contributing, you agree that your contribution is licensed under the repository's MIT license.
