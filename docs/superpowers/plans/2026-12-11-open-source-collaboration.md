# Open-source Collaboration and Platform Strategy Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make the public repository the complete source of truth for platform planning, contributor workflow, and development standards without exposing production deployment or signing resources.

**Architecture:** Keep one monorepo with native clients per platform. Share the signaling protocol, annotation semantics, privacy rules, and test vectors; keep capture, permissions, UI, distribution, and signing platform-specific. Treat `main` as release-only and `dev` as the integration branch for reviewed pull requests.

**Tech Stack:** Markdown documentation, GitHub pull-request and issue templates, Android/Kotlin, planned native iOS, planned HarmonyOS ArkTS/ArkUI, Node.js signaling service, WebRTC, WebSocket.

---

### Task 1: Define the canonical platform strategy

**Files:**
- Create: `docs/PLATFORMS.md`
- Modify: `docs/ROADMAP.md`
- Modify: `docs/IOS.md`
- Modify: `docs/STORE.md`

- [x] Document Android, iOS, and HarmonyOS product identities, markets, pricing, and release channels.
- [x] Define the shared contract: signaling messages, room lifecycle, annotation coordinates, TTL, privacy semantics, and compatibility tests.
- [x] Define platform-owned behavior: permissions, screen capture, overlays, UI, signing, store integration, and release tooling.
- [x] State that native clients remain the default and shared Kotlin code is only introduced after concrete duplication is proven.
- [x] Define a practical parity ladder and definition of done for each platform.

### Task 2: Define open-source collaboration and private operations

**Files:**
- Create: `docs/COLLABORATION.md`
- Modify: `CONTRIBUTING.md`

- [x] Separate public artifacts from company-only operations in a table.
- [x] Define contributor, platform maintainer, maintainer, and release-operator responsibilities.
- [x] Define `main`, `dev`, feature-branch, review, merge, and release rules.
- [x] Require rebase-before-review and squash/rebase-only merge history.
- [x] Document how an external iOS developer starts via fork/PR flow, then optionally receives branch write access without receiving production secrets.
- [x] Define commit conventions, test expectations, documentation requirements, and pull-request scope limits.
- [x] Define how `AGENTS.md` and `CLAUDE.md` reference the canonical collaboration policy.

### Task 3: Make pull requests and issues request the right context

**Files:**
- Modify: `.github/pull_request_template.md`
- Modify: `.github/ISSUE_TEMPLATE/bug_report.yml`
- Modify: `.github/ISSUE_TEMPLATE/feature_request.yml`
- Modify: `.github/workflows/ci.yml`

- [x] Require platform impact declarations in pull requests.
- [x] Require protocol compatibility, security/privacy, release, and rollback notes where applicable.
- [x] Make tests and device evidence explicit while allowing `N/A` with a reason.
- [x] Require bug reports to identify the platform instead of assuming Android.
- [x] Require feature requests to identify affected platforms and shared-contract changes.
- [x] Run CI on pushes to the `dev` integration branch.

### Task 4: Align contributor entry points

**Files:**
- Modify: `README.md`
- Modify: `README.zh-CN.md`
- Modify: `docs/DEPLOY.md`
- Modify: `docs/IMPLEMENTATION.md`
- Modify: `website/README.md`
- Modify: `docs/LAUNCH.md`

- [x] Link the platform strategy and collaboration guide from both READMEs.
- [x] Replace stale Android-only and self-host-only statements with the current official-APK plus optional-self-host model.
- [x] Keep historical implementation notes, but point future platform decisions to `docs/PLATFORMS.md`.
- [x] Ensure public documentation never contains production domains, credentials, signing material, or private deployment records.

### Task 5: Verify documentation consistency

**Files:**
- Verify: all modified Markdown and YAML

- [x] Run `git diff --check`.
- [x] Run a relative-link check for newly added documentation links.
- [x] Search changed text for known private production values and credential labels.
- [x] Run `npm test` in `server/` to ensure the public contract test suite remains green.
- [x] Run Android unit tests when the local SDK is available; otherwise record the exact blocker.

