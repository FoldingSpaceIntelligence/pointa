# Open-source collaboration and development workflow

pointa is developed in public, but production hosting and signing are operated
privately. Contributors should be able to build, test, and propose changes
without receiving company credentials.

## Public and private boundary

| Public in this repository | Private company resources |
|---|---|
| Client and server source code | Production server inventory and SSH access |
| Protocol and architecture documents | Cloud accounts and billing |
| Automated tests and test fixtures | Production WSS endpoint configuration |
| Self-hosting examples | TURN passwords and relay capacity settings |
| Release workflow definitions | Signing keys, keystores, and provisioning credentials |
| Public store identifiers | Store account recovery and legal records |
| Sanitized logs and screenshots | Personal data, screen recordings, APP filing records |

Public does not mean "publish the production secret in encoded form." The
official Android build may receive an endpoint through a protected release
environment, but source code, public configuration, logs, and documentation
must not contain the plaintext production endpoint or credentials.

## Roles

### Maintainer

- protects `main` and `dev`, reviews cross-platform changes, and owns releases;
- confirms privacy, protocol, store, and filing impact;
- decides when a platform directory becomes part of the supported product.

### Platform maintainer

- reviews changes in one platform directory;
- reproduces behavior on physical hardware for that platform;
- keeps platform setup and release notes current;
- does not automatically receive production hosting or signing secrets.

### Contributor

- starts from a fork or a dedicated feature branch;
- targets `dev` with a focused pull request;
- includes tests, evidence, and documentation for the change;
- reports security issues through [SECURITY.md](../SECURITY.md), not a public
  issue.

### Release operator

- controls protected environments and signing material;
- confirms version, checksum, store metadata, and filing status;
- may be a maintainer, but the role is operational rather than architectural.

## Branch model

| Branch | Purpose | Merge rule |
|---|---|---|
| `main` | Public releases only | Pull request from reviewed `dev`; no direct feature work |
| `dev` | Integration branch | Reviewed pull requests from feature branches |
| `feat/<area>-<topic>` | New behavior | Squash into `dev` after review |
| `fix/<area>-<topic>` | Bug fix | Squash into `dev` after review |
| `docs/<topic>` | Documentation only | Squash into `dev` after review |
| `spike/<platform>-<topic>` | Time-boxed feasibility work | Merge only after a written result or delete without merge |

Use an area such as `android`, `ios`, `harmony`, `server`, `protocol`, `website`,
or `infra`.

`main` and `dev` should be protected: require a pull request, passing required
checks, and at least one maintainer approval. Authors must not approve their own
changes.

History must remain linear. Feature branches should be rebased on the latest
`origin/dev` before review or merge. Do not create merge commits, and do not
force-push `main` or `dev`. Configure GitHub to allow squash or rebase merges
only:

- ordinary pull requests are squash-merged into `dev`;
- release pull requests move reviewed `dev` to `main` with rebase-and-merge or a
  fast-forward-only merge;
- topic branches are deleted after merge.

The goal is a readable first-parent history on both long-lived branches, with
each entry representing one reviewed change.

## Commit and pull-request conventions

Use Conventional Commit-style subjects:

```text
feat(android): add bilingual permission copy
fix(protocol): reject expired room rejoin
docs(platform): define iOS build variants
spike(harmony): validate screen capture
```

Pull requests should:

- solve one coherent problem;
- target `dev`;
- link an issue or explain why an issue is unnecessary;
- state the affected platforms;
- list exact tests and physical devices used;
- include screenshots or short recordings for visible changes;
- call out protocol, privacy, security, store, or release impact;
- remove private URLs, credentials, personal data, and screen content.

Avoid mixing unrelated refactors with behavior changes. A documentation-only
change must not silently modify application behavior.

## iOS contributor workflow

An external iOS developer can contribute entirely through forks and pull
requests at first:

1. Create an `ios/` implementation on a `spike/ios-replaykit` or feature branch.
2. Open a draft pull request against `dev` with the ReplayKit evidence,
   supported iOS versions, and known interaction limits.
3. Use a personal development certificate for local device builds. Never copy a
   company distribution private key into the repository or chat.
4. Keep the domestic and overseas configurations in the same Xcode project
   using separate schemes/targets and the identifiers in
   [PLATFORMS.md](PLATFORMS.md).
5. Add XCTest coverage for deterministic state and protocol logic.
6. Document setup, physical-device evidence, and unresolved App Review risk.

Once the contributor is trusted and the iOS directory is real:

1. Create an organisation team such as `pointa-ios`.
2. Grant that team repository write access, not organisation administration.
3. Protect `dev` and `main` so team access cannot bypass review.
4. Add an `ios/` owner to `CODEOWNERS`.
5. Keep distribution signing, App Store Connect administration, and protected
   environment secrets under release-operator control.

App Store Connect access, if needed for TestFlight, should use the least role
that supports the work. It is separate from GitHub repository access.

## Maintainer setup checklist

Before inviting regular contributors, configure the repository:

- [ ] Protect `main` and `dev`; block force pushes and deletion.
- [ ] Require pull requests and at least one approval for both protected
  branches.
- [ ] Disable merge commits and allow only squash or rebase merging.
- [ ] Require the server, Android, and website CI jobs before merging.
- [ ] Approve fork workflows only after inspecting the pull-request changes.
- [ ] Create platform teams when a real platform directory lands.
- [ ] Add `CODEOWNERS` for `android/`, `ios/`, `harmony/`, `server/`, and
  sensitive release paths.
- [ ] Put release signing and endpoint injection behind a protected GitHub
  environment with required reviewers.
- [ ] Keep organisation owners, billing, DNS, store administration, and signing
  recovery separate from day-to-day contributor access.

## HarmonyOS contributor workflow

The first HarmonyOS contribution is a feasibility spike, not a full UI port.
It should record supported device/API levels, screen-capture consent behavior,
WebRTC viability, and AppGallery restrictions. Production signing material
remains private even when the public certificate metadata is documented.

## Issue intake

Use labels to make triage predictable:

- platform: `platform:android`, `platform:ios`, `platform:harmony`;
- area: `area:protocol`, `area:ui`, `area:accessibility`, `area:release`,
  `area:website`, `area:docs`;
- risk: `security`, `privacy`, `store`, `blocked`;
- contribution level: `good first issue`, `help wanted`.

Cross-platform protocol or privacy issues stay open until every affected client
has either implemented the change or explicitly documented why it does not
apply.

## Testing expectations

| Change | Minimum evidence |
|---|---|
| Documentation only | Link check, `git diff --check`, no-secret review |
| Shared protocol | Server tests, compatibility notes, affected-client tests |
| Android behavior | `./gradlew test assembleDebug`, physical-device check |
| iOS behavior | XCTest and physical-device check |
| HarmonyOS protocol | `cd harmony/protocol && bun test` |
| HarmonyOS behavior | Platform unit tests and physical-device check |
| Website | Responsive check at 375px, 768px, and desktop |
| Release or signing | Dry-run build, checksum, secret scan, rollback note |

If a required device or SDK is unavailable, say exactly what could not run. Do
not replace evidence with "looks fine."

## Development standards

### Shared

- Keep screen content, microphone media, credentials, and personal data out of
  logs.
- Treat protocol changes as versioned compatibility work.
- Put deterministic behavior behind tests.
- Keep annotations normalized and short-lived.
- Never add remote input injection, covert recording, or account-based device
  surveillance.

### Android

- Use Kotlin and the existing XML/View architecture unless a separate proposal
  approves a framework change.
- Put user-facing strings in resources before adding another language.
- Keep platform permissions explainable in the UI and store listing.
- Add JVM tests for state, migration, layout invariants, and obfuscation logic.

### iOS

- Use native Swift APIs and ReplayKit; do not imitate Android's overlay model.
- Separate domestic and overseas build configuration without forking the source.
- Include screen-sharing and microphone purpose text in the product design.
- Do not treat a simulator result as proof for ReplayKit or WebRTC devices.

### HarmonyOS

- Use the registered `com.pointa.app.hos` identity.
- Verify permissions and capture behavior on real HarmonyOS devices.
- Do not copy Android package names or bridge unsupported APIs.

### Server and operations

- Keep the reference service stateless and limited to pairing and SDP/ICE
  forwarding unless a public design changes that boundary.
- Production rate limits, TURN credentials, and abuse controls are operator
  responsibilities.
- Public deployment examples use placeholders, not company endpoints.

## AI coding agents

Coding agents follow the same product and review rules as human contributors.

- A root `AGENTS.md` should be a short entry point for tools that discover it.
- `CLAUDE.md` may import `AGENTS.md` instead of duplicating the same rules.
- Branch and release rules in agent instructions must match this document:
  feature branches start from `dev`, pull requests target `dev`, and `main`
  remains release-only.
- Agent instructions may summarize hard constraints, but this document,
  [PLATFORMS.md](PLATFORMS.md), and [PROTOCOL.md](PROTOCOL.md) remain the source
  of truth.
- Platform-specific instructions belong in the relevant platform directory once
  that directory exists.
- Agent instructions must never contain production endpoints, credentials, or
  private operational details.
- A pull request that changes agent instructions must also update the canonical
  document when it changes project policy.

## Review and merge

- Review correctness before style.
- Require protocol, privacy, or platform review when the change crosses those
  boundaries.
- Rebase the topic branch on current `origin/dev` before the final approval.
- Squash-merge ordinary pull requests; never create merge commits.
- Release to `main` with rebase-and-merge or fast-forward only.
- Delete merged feature branches.
- Tag releases from `main` after the linear release pull request lands.

## Documentation map

- Product identities and platform boundaries: [PLATFORMS.md](PLATFORMS.md)
- Signaling contract: [PROTOCOL.md](PROTOCOL.md)
- Current Android implementation: [IMPLEMENTATION.md](IMPLEMENTATION.md)
- Android deployment and self-hosting: [DEPLOY.md](DEPLOY.md)
- Releases and protected secrets: [RELEASE.md](RELEASE.md)
- Store, signing, and APP filing notes: [STORE.md](STORE.md)
- iOS constraints: [IOS.md](IOS.md)

