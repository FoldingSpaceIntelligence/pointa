# HarmonyOS client planning placeholder

Status: **planning only, not implemented**.

This directory reserves the HarmonyOS platform boundary and records the first
feasibility plan. It intentionally contains no DevEco project, ArkTS source, or
release artifact yet.

## Product identity

| Market | Product | Package name | Price |
|---|---|---|---|
| Mainland China | 指点一下 | `com.pointa.app.hos` | Free |

The HarmonyOS package name must remain distinct from the Android package. The
release signing identity exists, but that does not imply a working client or
AppGallery approval.

## First milestone

The first contribution is a focused feasibility spike:

1. Verify screen capture and the visible system consent experience.
2. Verify microphone capture and playback.
3. Measure foreground and background behavior during a remote-help session.
4. Prove a supported WebRTC transport path.
5. Confirm annotation delivery and lifecycle behavior.
6. Review AppGallery permission, privacy, and distribution requirements.

Use a physical HarmonyOS device. Emulator output is not sufficient evidence for
screen capture, microphone, or background behavior.

## Planned direction

Use ArkTS and ArkUI for the native surface unless the spike proves a supported
alternative. Do not copy Android APIs, overlay assumptions, or the Android
package name into this client.

After the spike passes, the planned implementation areas are:

```text
harmony/
├── AppScope/
├── entry/                main application module
├── protocol/             shared contract tests and mappings
└── docs/                 device evidence and setup notes
```

These paths are not created yet.

## Collaboration boundary

- Start on `spike/harmony-capture` or a focused feature branch.
- Open a draft pull request against `dev`.
- Document the device model, HarmonyOS version, consent UI, and test result.
- Keep distribution signing material private.
- Do not upload a final domestic package or claim AppGallery availability
  before APP filing and store review.

See [platform strategy](../docs/PLATFORMS.md), [store notes](../docs/STORE.md),
and [collaboration rules](../docs/COLLABORATION.md).

