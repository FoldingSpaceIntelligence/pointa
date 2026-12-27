# Changelog

All notable public changes are recorded here. The project follows semantic versioning once a stable release exists.

## [1.0.6] - 2026-12-27

### Changed

- Android, iOS, and HarmonyOS now share version name `1.0.6` and build number `27`.
- Android: Apple-style minimal redesign — white base, flat black primary button, no card strokes or shadows. Brand green is now used only for "live" status and coral red only for pointing marks and stop / hang-up actions.
- Android: home shows only the headline and two large role buttons (我不会 / 我来教, "I need help" / "I’ll help") with the one-line explanation inside each button.
- Android: the microphone and hang-up controls stay visible for the whole call, the call status dot follows the call state, and the learner screens share one layout across preparing / waiting / connected / ended.
- Android: six help, gesture and connected-state strings no longer use internal role words or colour-dependent wording (zh + en).

## [1.0.5] - 2026-12-25

### Changed

- Android, iOS, and HarmonyOS now share version name `1.0.5` and build number `26`.
- Android: the global build now includes English UI strings for core flows — home, permissions and screen sharing, call controls, help, and error messages — and uses the launcher name `pointa` (#30). Core flows are in English; some secondary screens remain localized progressively.

### Added

- Android: the Help page now includes a privacy and permissions link that opens the localized privacy policy (`https://pointa.foldingspace.tech/privacy-en.html` on global builds, `https://pointa.foldingspace.tech/privacy.html` on domestic builds) (#40).

## [1.0.4] - 2026-12-23

### Changed

- Android, iOS, and HarmonyOS now share version name `1.0.4` and build number `25`.
- Android: removed the four legacy inline help screenshots (one embedded third-party personal data, and another an old room number) and replaced them with numbered text-only step cards; the boundary statement and the app filing number `粤ICP备2026013551号-7A` remain (#47).
- Includes the 1.0.3 changes: the Android Phase 1A interface refresh (#29) and the domestic in-app filing number (#44).

## [1.0.3] - 2026-12-23

### Changed

- Android, iOS, and HarmonyOS now share version name `1.0.3` and build number `24`.

### Added

- Android: refreshed the Chinese interface with the Phase 1A design tokens and priority screen updates (#29).
- Android: the domestic help page now shows the app filing number `粤ICP备2026013551号-7A` and links to https://beian.miit.gov.cn (#44).

## [1.0.2] - 2026-12-13

### Changed

- GitHub Releases now publish both the official Android APK and the HarmonyOS HAP.
- The release workflow installs and caches Huawei Command Line Tools 26.0.1 on Linux.
- HarmonyOS release builds embed the encoded official signaling endpoint while source builds remain unconfigured.

### Notes

- The HarmonyOS HAP is an unsigned developer artifact and must be signed with a Huawei certificate and provisioning profile before physical-device installation.

## [1.0.1] - 2026-12-13

### Changed

- Reworked the in-app guide into four captioned, step-by-step screenshots.
- Preserved the native broadcast picker view while sharing so the system lifecycle remains stable.

### Fixed

- Prevented a healthy waiting room from being re-registered and replaced with a second room number.
- Ended ReplayKit broadcasts immediately through the extension notification instead of waiting for another screen frame.
- Restored the iOS teacher video canvas to the available screen area with a compact bottom control reserve.

## [1.0.0] - 2026-12-13

### Added

- Added the in-app usage guide and compact helper call layout across iOS, Android, and HarmonyOS.
- Added learner permission recovery and room-resume support for short signaling disconnects.
- Added app-controlled ReplayKit broadcast shutdown on iOS.

### Changed

- Unified all client version names at `1.0.0` and advanced build numbers to `21`.
- Shared room invitations as plain text without URLs so they can be sent through WeChat.
- Restored the iOS helper video canvas to use the available screen while retaining a compact control area.

### Fixed

- Reset stale WebRTC failures before entering teacher pairing and stopped stale state from blocking the keypad.
- Preserved a waiting room when the learner briefly backgrounds the app to share the room number.

## [0.10.0] - 2026-12-11

### Changed

- Unified the Android package identity under `com.pointa.app` for the new pointa brand.
- Reserved `com.pointa.app` as the canonical identifier for future Android, iOS, and Harmony releases.

## [0.9.11] - 2026-12-10

### Changed

- Release builds now read the official WSS endpoint from a GitHub Actions secret, encode it in the APK, and decode it only at runtime.
- Android releases now publish one official APK with the built-in service while keeping the custom-server override for self-hosting.
- Restored compact floating mic and hang-up controls on the helper call screen.

## [0.9.10] - 2026-12-10

### Changed

- Added learner-side microphone mute and an icon-based end action to the floating help banner.
- Collapsed the helper call controls into a compact edge handle after a short timeout.
- Raised screen capture from a 720px long edge to 1920px, 24fps, with resolution-first encoding up to 6 Mbps.
- Renamed the GitHub repository and local project directory from `pointat` to `pointa`.

## [0.9.9] - 2026-12-09

### Changed

- Updated the English lockup to lowercase `pointa`, with a black wordmark and only the `t` in coral red.
- Added a low-density interactive particle field to the website and brand page.
- Made the phone previews remain visible when Safari does not run entrance animations.

### Fixed

- Declared microphone access on the Android screen-sharing foreground service so learners on Android 14+ can send their voice back to the helper.

## [0.9.8] - 2026-12-09

### Changed

- Updated the English project name to `pointa`; the English lockup is `POINTA` with a red `T`.
- Added an official brand page and shared icon geometry across the website and Android app.
- Matched the Android home-screen mark to the launcher icon.
- Replaced the ended-session “close app” action with “return home”.

## [0.9.7] - 2026-12-09

### Changed

- Reduced the top-center active-help overlay back to the compact size used by the previous bottom pill.
- Renamed the Chinese product to “指点一下”; the English name remains `pointat`.

## [0.9.6] - 2026-12-09

### Changed

- Moved the active-help overlay from the bottom edge to the top center so it no longer sits over bottom navigation.
- Kept the overlay below the status bar and display cutout, with a larger dedicated stop target.

## [0.9.5] - 2026-12-09

### Changed

- Gave the helper microphone control a solid dark background so it remains visible over bright screen content.
- Hid and cleared the learner room code immediately after the helper connects.
- Detect a stopped sharing service when the learner returns to the room screen and show the ended state instead of stale connection information.
- Extended bottom sheets behind the system navigation area so the sheet keeps one continuous surface.
- Replaced the overlay permission guide with a four-screen animated walkthrough showing where to tap and how to return.

### Fixed

- Prevented a consumed room code from being mistaken for an active session.

## [0.9.4] - 2026-12-09

### Added

- Added a one-tap "return to phone home" action after the helper connects.
- Added "request help again" and "close app" actions to the ended state.

### Changed

- Built-in server addresses are masked in the settings sheet.
- User-defined server addresses remain visible and editable.

## [0.9.3] - 2026-12-09

### Changed

- Tapping "I need help" now opens Android's screen-sharing confirmation immediately for all returning users.
- Microphone and notification permissions moved from the home flow to the room flow.
- Added a mandatory styled overlay-permission guide with a three-step animated walkthrough.
- Replaced the system server-address dialog with a branded in-app sheet and inline validation.
- Added the running app version to the home screen.

### Fixed

- Screen capture no longer starts until the required overlay permission is enabled.

## [0.9.2] - 2026-12-09

### Changed

- Moved one-time learner permissions and screen-sharing confirmation into a bottom sheet on the home screen.
- Repeat learner sessions now skip setup and go directly to the sharing confirmation.
- After Android approves screen sharing, the learner lands on a focused room-number screen.
- Hid the floating stop pill while the room-number screen is visible to prevent overlap.

### Fixed

- Added a visible failure state when the room code cannot be generated.
- Notified the learner when the helper ends the session.

## [0.9.1] - 2026-12-08

### Fixed

- Migrated legacy local/LAN server settings to the private build's injected WSS default.
- Preserved the open-source build's ability to start with no default server.

### Added

- Public project documentation, website, roadmap, issue templates, and contribution/security policies.
- iOS research path and recommended interaction constraints.

### Verified

- Public signal health endpoint, strict TLS, WSS registration, TCP/UDP TURN, and ICE discovery.
- Android release APK signature and server URL migration tests.

## [0.9.0] - 2026-12-08

### Added

- Initial end-to-end Android screen sharing, audio, annotation overlay, and six-digit pairing.
- Public TURN deployment support.
- Aspect-ratio-aware annotation mapping.
- Signaling-loss resilience after media connection.

## [0.1.0] - 2026-12-08

### Added

- First public open-source repository snapshot.
