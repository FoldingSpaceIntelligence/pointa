<p align="center">
  <a href="docs/media/pointa-en.mp4?raw=true">
    <img src="docs/media/pointa-en.jpg" width="100%" alt="Watch pointa in 30 seconds: a circle around Font size appears on both phones">
  </a>
</p>

<h1 align="center">pointa · 指点一下</h1>

<p align="center"><strong>English brand: pointa · 中文品牌：指点一下</strong></p>

<p align="center">An open-source Android remote-guidance tool that lets you see a family member's screen and point directly to the next step.</p>

<p align="center"><a href="docs/media/pointa-en.mp4?raw=true"><strong>▶ Watch the 30-second demo</strong></a> · <a href="docs/media/pointa-zh.mp4?raw=true">中文版</a></p>

<p align="center"><em>Animated demo with an English mockup. The current Android app UI is in Chinese; iOS is still in validation.</em></p>

<p align="center">
  <a href="README.zh-CN.md">中文</a> ·
  <a href="https://github.com/FoldingSpaceIntelligence/pointa/releases/tag/v1.0.4">Download Android APK</a> ·
  <a href="https://pointa.foldingspace.tech">Website</a> ·
  <a href="https://pointa.foldingspace.tech/brand.html">Brand</a> ·
  <a href="docs/ROADMAP.md">Roadmap</a>
</p>

pointa began with a familiar problem: trying to teach a parent how to use a phone from far away. A phone call cannot show which button they are looking at, and the person helping cannot see whether an instruction worked. pointa makes that feedback visible.

Two phones, one app:

1. The learner taps **I need help** and Android immediately asks for screen-sharing consent.
2. Microphone and notification permissions are requested on the room screen.
3. The overlay permission is mandatory. A visual walkthrough blocks the room until the learner enables it.
4. The learner receives a six-digit room code.
5. The helper enters the code, sees the learner's screen, speaks, and points directly. Every mark fades after three seconds.

**pointa only points. It does not control the phone, record the screen, or require an account.**

## Project status

| Area | Status |
|---|---|
| Android app | v1.0.4 (versionCode 25) domestic APK; Chinese UI; v1.0.2 passed end-to-end physical-device testing |
| Signaling service | Node.js, tested |
| WebRTC screen and audio | Working over public WSS and TURN |
| Chinese | Available |
| English app UI | In progress; not in the current public APK |
| iOS | Native Swift prototype in device validation; free China and paid overseas App Store variants not yet released (no App Store upload) |
| HarmonyOS | Signing identity and DevEco scaffold ready; unsigned developer HAP published; screen-capture and WebRTC feasibility in progress, not yet a usable remote-help client |
| Public Android build | v1.0.4 APK includes the official server; custom server optional; the paid Google Play global variant is not in production |

The current release is [`1.0.4`](https://github.com/FoldingSpaceIntelligence/pointa/releases/tag/v1.0.4).
The domestic APK is 44,675,069 bytes with SHA-256
`442426cedc075b530889bc12aace7001a39559cbb2d2e27fe62ad037bd311246`.
The GitHub release includes the official domestic Android APK and an unsigned
HarmonyOS developer HAP. The APK includes the encoded official signaling
service, so a first-time user can start without deploying infrastructure;
advanced users can still switch to their own server. The HAP is a developer
artifact: it must be signed with a Huawei certificate and provisioning profile,
and the HarmonyOS client is not yet usable for remote help.

The source-of-truth plan for Android, iOS, HarmonyOS, market variants, and
release identity is [docs/PLATFORMS.md](docs/PLATFORMS.md).

## Why the product is small

- No account, contact list, device list, cloud history, or recording.
- The signaling server pairs sessions and forwards WebRTC SDP/ICE messages; it does not carry screen content.
- Screen, voice, and annotations use WebRTC. TURN is optional but usually required across mobile networks.
- Android's system screen-sharing consent remains visible and can be ended at any time.
- iOS cannot present a cross-app annotation layer the same way Android can. It uses a native prototype with open defects and is not presented as complete.

## Try the interface

Open the static interaction prototype:

```bash
cd prototype
python3 -m http.server 4173
```

Then visit `http://127.0.0.1:4173/`.

## Run the signaling server

Requirements: Node.js 20 or newer.

```bash
cd server
npm install
npm test
npm start
```

Health check: `http://127.0.0.1:8080/health`

The server exposes:

- `GET /health`
- `GET /ice`
- WebSocket pairing and SDP/ICE forwarding

See [server deployment](docs/SERVER.md) and [protocol](docs/PROTOCOL.md) for details.

## Build Android

Requirements: JDK 17 and an Android SDK with API 36.

```bash
cd android
./gradlew assembleDomesticDebug
```

Official release builds receive the WSS endpoint from the `POINTAT_SERVER_URL` GitHub Actions secret. The build encodes it as `DEFAULT_SERVER_URL_OBFUSCATED`; the client decodes it only at runtime.

```bash
cd android
POINTAT_SERVER_URL='wss://your-signal.example.com' ./gradlew assembleDomesticRelease
```

Omit `POINTAT_SERVER_URL` for a local build that asks for a signaling server on first launch:

```bash
./gradlew assembleDomesticRelease
```

The encoding prevents casual plaintext inspection; it is not a secret boundary. A client that can connect to the endpoint can eventually recover it.

## Self-hosting

The public deployment example contains a signaling service, Caddy for TLS/WebSocket proxying, and coturn for NAT traversal.

```bash
cd infra
cp .env.example .env
# Set DOMAIN, EXTERNAL_IP, and TURN_PASSWORD.
docker compose -f docker-compose.public.yml up -d --build
```

Required public ports: `80/tcp`, `443/tcp`, `3478/tcp`, `3478/udp`, and the configured TURN relay range. See [deployment](docs/DEPLOY.md).

## Architecture

```text
Android learner                         Android helper
MediaProjection + microphone            screen renderer + microphone
overlay annotations        WebRTC        drawing canvas
        │                    P2P/TURN             │
        └──────── WebSocket signaling ─────────── ┘
                    6-digit pairing
```

- Android: Kotlin, XML layout, MediaProjection, WebRTC, WebSocket.
- Signaling: Node.js and `ws`; no database.
- Media: WebRTC; TURN is only a fallback when direct connectivity fails.
- Annotation coordinates are normalized to the shared screen.

## Roadmap

The next work is focused on iOS device validation and App Store readiness, release quality, bilingual app UI, accessibility, and clearer connection states.

Read [docs/ROADMAP.md](docs/ROADMAP.md) and [docs/IOS.md](docs/IOS.md).

## Contributing

Contributions are welcome, especially device testing, accessibility feedback, Chinese/English copy review, Android compatibility reports, and self-hosting documentation.

Read [CONTRIBUTING.md](CONTRIBUTING.md) and
[docs/COLLABORATION.md](docs/COLLABORATION.md) before opening a pull request.
The collaboration guide explains the public/private boundary, branch and review
rules, and how an external iOS developer can work without production secrets.
Security issues should follow [SECURITY.md](SECURITY.md), not the public issue
tracker.

Release tags and signing setup are documented in [docs/RELEASE.md](docs/RELEASE.md).

China Android store and APP filing notes are in [docs/STORE.md](docs/STORE.md).
Platform responsibilities and the three-platform roadmap are in
[docs/PLATFORMS.md](docs/PLATFORMS.md).

## License

MIT. See [LICENSE](LICENSE).
