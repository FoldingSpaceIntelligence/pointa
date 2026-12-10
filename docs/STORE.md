# China Android store notes

This is an engineering checklist, not legal advice. Confirm current requirements with Xiaomi and the relevant regulator before submitting.

## Canonical app identity

Use `com.pointa.app` consistently when preparing store listings and APP filing materials:

| Platform | Identifier |
|---|---|
| Android | `com.pointa.app` |
| iOS | `com.pointa.app` |
| HarmonyOS | `com.pointa.app` |

The old `com.pointat.app` package belongs to pre-0.10 test builds and must not be used for new store listings or APP filing.

## Is pointa a standalone app?

No. pointa uses:

- a WebSocket signaling server;
- WebRTC media and optional TURN relay;
- microphone and screen capture;
- a network path between two devices.

No login does not make an app offline. pointa cannot honestly be submitted as a fully standalone/offline app while keeping its remote-help functionality.

## APP filing

Apps that provide internet information services in mainland China are subject to the Ministry of Industry and Information Technology APP filing process. The filing portal is:

- https://beian.miit.gov.cn/

The app distribution platform must verify filing before distributing a covered app. The backend domain may also need its own domain/ICP filing when hosted in mainland China; verify this with the cloud provider.

Expected materials usually include:

- developer/company identity;
- app name, package name, platform, and signature information;
- service domain and backend details;
- privacy policy and permission explanations;
- APP filing number once issued.

## Xiaomi review considerations

- Register a Xiaomi Open Platform developer account.
- Check the current Xiaomi submission form for required qualifications. Software copyright or a valid authorization is commonly requested.
- Disclose screen sharing, microphone, notifications, and overlay access with clear in-app purpose text.
- Explain that the helper can see the learner's screen but cannot control the device.
- Provide a reachable privacy policy and support channel.
- Use the official release APK for store submission. It includes the official service by default, while advanced users may switch to a self-hosted server.

## Current product advantages

- No account or login system.
- No cloud recording or screen-content storage.
- No device list or remote-control capability.
- Session-specific system screen-sharing consent.
- Mandatory overlay-permission explanation before capture starts.

These simplify the privacy review, but they do not remove APP filing because the product is networked.
