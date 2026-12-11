## Summary

What user, protocol, accessibility, privacy, or release problem does this
solve?

Closes #

## Platform impact

- [ ] Shared contract / protocol
- [ ] Android
- [ ] iOS
- [ ] HarmonyOS
- [ ] Signaling server
- [ ] Website
- [ ] Deployment or release tooling
- [ ] Documentation only

Affected variants:

- [ ] Mainland China
- [ ] Overseas / Google Play / App Store
- [ ] Both
- [ ] Not applicable

## What changed

Describe the implementation and the files or subsystems that changed.

## Compatibility and boundaries

- Does this change the WebSocket protocol, room lifecycle, annotation format,
  permissions, pricing, package identity, or store behavior?
- Which clients remain compatible, and which need a follow-up?
- What is intentionally out of scope?
- Does it preserve “point only, never control” and the three-second annotation
  TTL?

## Verification

List exact commands and results. Mark unavailable checks as `N/A` with the
reason.

- [ ] `cd server && npm test`
- [ ] `cd android && ./gradlew test assembleDebug`
- [ ] Physical Android device test
- [ ] iOS XCTest / physical-device test
- [ ] HarmonyOS unit test / physical-device test
- [ ] Website check at 375px, 768px, and desktop
- [ ] Documentation links and `git diff --check`

Commands:

```text

```

Devices / OS / network:

```text

```

Screenshots or recordings:

## Privacy, security, and private resources

- [ ] No production signaling URL, TURN credential, signing key, provisioning
  profile, store credential, phone number, personal data, or screen recording is
  included.
- [ ] Logs and screenshots are sanitized.
- [ ] New permissions, data collection, or network behavior are documented.
- [ ] Public source builds still have no committed production default endpoint.
- [ ] Security-sensitive behavior follows `SECURITY.md`.

## Release impact

- [ ] No release action required.
- [ ] Version, changelog, or store metadata must change.
- [ ] Signing, APP filing, or platform review impact must be handled by a release
  operator.
- [ ] Rollback or migration steps are documented below.

Release notes:

## Review checklist

- [ ] The pull request targets `dev`, not `main`.
- [ ] The change is focused and does not include unrelated refactors.
- [ ] The branch is rebased on current `origin/dev` and contains no merge commit.
- [ ] Tests cover deterministic behavior.
- [ ] Shared protocol and platform docs are updated where required.
- [ ] `AGENTS.md` / `CLAUDE.md` guidance stays consistent if agent workflow
  changed.
- [ ] The author did not approve their own pull request.
