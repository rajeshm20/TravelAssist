# TravelAssist modernization, security and delivery roadmap

Status: proposed after repository audit on 2026-12-15

Tracking issue: https://github.com/rajeshm20/TravelAssist/issues/3

Threat model: [docs/security-threat-model.md](security-threat-model.md)

GitHub Epic/backlog index:

- [Epic 1: Stabilize and close high-risk paths](https://github.com/rajeshm20/TravelAssist/issues/4) · [Backlog](https://github.com/rajeshm20/TravelAssist/issues/8)
- [Epic 2: Permission and privacy foundation](https://github.com/rajeshm20/TravelAssist/issues/5) · [Backlog](https://github.com/rajeshm20/TravelAssist/issues/9)
- [Epic 3: Active-trip UX and reliability](https://github.com/rajeshm20/TravelAssist/issues/6) · [Backlog](https://github.com/rajeshm20/TravelAssist/issues/10)
- [Epic 4: Protected sync and release readiness](https://github.com/rajeshm20/TravelAssist/issues/7) · [Backlog](https://github.com/rajeshm20/TravelAssist/issues/11)

GitHub story index:

- Epic 1: [#12 Protect imported and synced GPX paths](https://github.com/rajeshm20/TravelAssist/issues/12), [#13 Fail closed on malformed or unknown encrypted data](https://github.com/rajeshm20/TravelAssist/issues/13), [#14 Establish reproducible security verification](https://github.com/rajeshm20/TravelAssist/issues/14), [#15 Remove misleading authentication and security gates](https://github.com/rajeshm20/TravelAssist/issues/15)
- Epic 2: [#16 Request permissions only at user intent](https://github.com/rajeshm20/TravelAssist/issues/16), [#17 Provide a privacy center](https://github.com/rajeshm20/TravelAssist/issues/17), [#18 Control retention, export, and deletion](https://github.com/rajeshm20/TravelAssist/issues/18), [#19 Keep the app account-free for core trips](https://github.com/rajeshm20/TravelAssist/issues/19)
- Epic 3: [#20 Redesign the active-trip dashboard](https://github.com/rajeshm20/TravelAssist/issues/20), [#28 Make stale and degraded states actionable](https://github.com/rajeshm20/TravelAssist/issues/28), [#29 Deliver accessible adaptive trip UI](https://github.com/rajeshm20/TravelAssist/issues/29), [#30 Use transparent privacy-safe alerts](https://github.com/rajeshm20/TravelAssist/issues/30)
- Epic 4: [#31 Define protected sync and key lifecycle](https://github.com/rajeshm20/TravelAssist/issues/31), [#32 Make sync versioned and conflict-safe](https://github.com/rajeshm20/TravelAssist/issues/32), [#33 Migrate existing installs safely](https://github.com/rajeshm20/TravelAssist/issues/33), [#34 Complete release and TestFlight readiness](https://github.com/rajeshm20/TravelAssist/issues/34)

## Product direction

TravelAssist should feel like a calm, trustworthy trip companion: one clear active-trip surface, explicit permission explanations, reliable arrival alerts, and local-first data controls. The product should not require an account for core tracking, and every cloud feature should be opt-in with a plain-language data explanation.

### Primary user journeys

1. Plan a trip: choose destination, arrival buffer, transport mode, and alert style.
2. Start safely: show a preflight checklist for location, notifications, battery, and privacy settings.
3. Monitor confidently: show ETA confidence, last location update, battery impact, and a prominent pause/stop control.
4. Recover gracefully: explain stale location, denied permissions, poor signal, or unavailable weather instead of silently failing.
5. Finish and control data: show trip summary, allow export/delete, and make retention and sync state visible.

## Audit findings

| Priority | Finding | Evidence | Required response |
|---|---|---|---|
| P0 | Fake authentication path | `TestLoginViewModel` returns success randomly and `LoginView` presents sign-in UI without a real identity provider | Removed unused login files; do not ship account UI until Sign in with Apple or a real backend exists |
| P1 | Path traversal risk | GPX filenames were appended directly to Documents/Application Support/iCloud paths | Added leaf-name validation before local and iCloud path construction |
| P1 | Crypto downgrade risk | Unknown GPX envelope bytes were treated as plaintext | Unknown formats now fail closed; explicit legacy XML remains readable for migration |
| P1 | Cloud location data was plaintext | History and journey-plan JSON were written directly to iCloud Documents | New writes are now authenticated/encrypted; legacy JSON is readable only for migration. Replace file-based sync with versioned protected records before broad multi-device rollout |
| P1 | Key lifecycle is under-specified | GPX key is synchronizable and uses `AfterFirstUnlock`; no recovery/rotation policy is documented | Define device/cloud threat model, key rotation, export recovery, and deletion semantics before enabling multi-device sync |
| P1 | Permission scope is broad | Background location, fetch, processing, microphone, speech, weather, and iCloud capabilities are present | Request each permission just-in-time; remove unused capabilities and explain battery/privacy impact |
| P2 | Privacy copy is incomplete/inconsistent | Policy says location is only used while using the app while background tracking is supported; retention and diagnostics are not defined | Rewrite policy and in-app privacy center from actual data flows |
| P2 | Notification previews exposed destination context | Progress and next-trip notifications used trip titles by default | Added an opt-in setting; generic notification copy is now the default |
| P2 | Active-trip status could remain falsely reassuring | The UI showed the last update but had no stale-fix threshold | Added a 2-minute stale-location warning with periodic freshness checks |
| P1 | Fake incoming-call UI was deceptive and policy-sensitive | Trip alerts could present a simulated incoming call and impersonating copy | Replaced the full-screen call UI with a transparent Trip Alert dialog and explicit read-aloud action |
| P2 | Background processing capability was broader than implementation | The app registers `BGAppRefreshTask`, not `BGProcessingTask`, while the plist advertised `processing` | Removed the unnecessary background mode; retain only location and fetch |
| P1 | Location permission was requested from the decorative splash screen | Splash startup requested authorization and began standard updates before a route or trip was selected | Splash now uses a fallback region and defers location access to an explicit route/trip action |
| P1 | Recent destination cache was plaintext in `UserDefaults` | Search history included names and coordinates in raw serialized JSON | New writes are authenticated/encrypted with a legacy migration read path |
| P1 | GPX sync swallowed file errors | Failed iCloud coordination/read/write operations returned as success | GPX sync now fails explicitly and preserves the last known-good local file |
| P1 | Widget payload exposed planned-trip titles and coordinates | App-group data and lock-screen widget UI carried destination details by default | Widget sync now redacts sensitive content and coordinates unless the user opts in |
| P1 | GPX parser accepted malformed/unbounded input | Invalid coordinates, parser errors, and oversized point sets were not rejected | Added size/count bounds, coordinate validation, and fail-closed XML parsing |
| P1 | Regression verification was not wired to CI | The repository had a test script but no workflow invoking it | Added macOS CI with read-only contents permission, timeout, and cancellation |
| P1 | iOS privacy manifests were missing | Runtime UserDefaults/app-group access was not declared in checked-in manifests | Added privacy manifests for app and widget and wired them into XcodeGen resources |
| P2 | Jailbreak heuristics are used as a hard app gate | `AppRootView` blocked all use based on brittle filesystem/debugger heuristics | Removed the hard block; keep any future signal advisory and protect sensitive operations with real platform security controls |
| P2 | Dead commented authentication code suggested unsupported security behavior | A fully commented biometric/session-token sample included unrelated banking branding and token flows | Removed the dead file; authentication remains deliberately out of scope until a real identity design exists |
| P1 | XcodeGen configuration drifted from the working Xcode project | Bundle IDs, widget target/source path, plist files, and entitlements differed between `project.yml` and `project.pbxproj` | Aligned `project.yml` with the checked-in app/widget targets and capability files |
| P2 | CI verification is not reproducible here | Test script is not executable and the available environment cannot reach CoreSimulator | Fix script permissions and run on a macOS CI runner with a pinned simulator/runtime |

## Target architecture

- `TripSessionStore`: one source of truth for active trip state, history, and retention.
- `PermissionCoordinator`: handles location, notifications, speech, and weather permissions with purpose-specific copy.
- `PrivacyCenter`: sync toggle, retention period, export, delete-all, diagnostics opt-in, and current data inventory.
- `SecureFileStore`: validates filenames, applies file protection, authenticates encrypted envelopes, and reports migration failures.
- `SyncEngine`: versioned conflict-safe sync with bounded payloads, cancellation, retry/backoff, and no raw location logging.
- `TripHealthMonitor`: detects stale fixes, low battery, denied permissions, route mismatch, and background suspension.
- Swift Testing plus UI tests for permission-denied, offline, stale-location, migration, and delete flows.

## Security and privacy requirements

- No password fields or local authentication simulation in production code.
- Core trip tracking works without an account.
- Default to device-only storage; cloud sync is opt-in per data class.
- Encrypt sensitive files with authenticated envelopes; fail closed on unknown versions and rotate keys deliberately.
- Use `ThisDeviceOnly` keychain items for device-only secrets. For cross-device sync, design an explicit user-approved recovery key or protected CloudKit model rather than silently syncing raw keys.
- Never log coordinates, GPX contents, tokens, or full error payloads.
- Validate all imported/synced identifiers, filenames, URLs, dates, coordinates, and payload sizes.
- Redact notification previews by default when a destination or route could reveal sensitive information.
- Provide delete/export verification and document cloud deletion limitations.
- Add dependency, secret, static-analysis, and release-entitlement checks to CI.

## Feature plan

### MVP refresh

- Unified active-trip dashboard with ETA, confidence, last fix, and stop/pause.
- Permission preflight and actionable recovery states.
- Privacy Center with data inventory, retention, export, delete, and sync controls.
- Reliable arrival notification that is clearly labeled as a TravelAssist alert, not a real phone call.
- Dark mode, Dynamic Type, VoiceOver labels, reduced-motion support, and localization-ready copy.

### Next wave

- Offline route snapshot and degraded-mode ETA.
- Battery-aware monitoring profiles.
- Trip sharing as an explicit, expiring, user-revocable link; no continuous sharing by default.
- Safety check-in timer with local-only escalation options.
- Secure multi-device sync after the threat model and key recovery design are approved.

### Later / gated

- Account-backed sync, analytics, or social features only after a backend security review, data-processing inventory, abuse model, and incident response plan.

## Milestone: Trusted trip experience 1.0

Target window: 2026-12-21 through 2027-02-12 (8 weeks, four 2-week sprints). Each sprint ends with a demo, risk review, and shippable increment.

### Sprint 1 — Stabilize and close high-risk paths (Dec 21, 2026–Jan 1, 2027)

Stories:

- As a user, imported or synced GPX metadata cannot write outside app-owned storage.
- As a user, corrupt or unknown encrypted files fail safely with a recoverable message.
- As a maintainer, CI runs tests on a pinned iOS simulator.

Tasks: add unit tests for filename validation and crypto envelopes; remove dead auth code; fix test script executable mode; add SwiftLint/static checks; inventory entitlements and permissions; define a threat model and data-flow diagram.

Exit criteria: no P0/P1 known code findings without an owner; security tests pass; CI is green on a clean runner.

### Sprint 2 — Permission and privacy foundation (Jan 4–Jan 15, 2027)

Stories:

- As a user, I understand why each permission is requested before the system prompt.
- As a user, I can see, export, retain, or delete my trip data.
- As a user, I can use core tracking without creating an account.

Tasks: build `PermissionCoordinator`; add Privacy Center; implement retention policy; add delete/export audit tests; rewrite privacy copy to match runtime behavior; remove unused capabilities and permission keys.

Exit criteria: permission-denied and delete flows are tested; privacy review signs off; no hidden default sync.

### Sprint 3 — Active-trip UX and reliability (Jan 18–Jan 29, 2027)

Stories:

- As a traveler, I can tell whether ETA is trustworthy and what to do when it is stale.
- As a traveler, I can pause or stop tracking from every active-trip state.
- As a traveler, alerts are useful without exposing my destination on a lock screen.

Tasks: redesign active-trip dashboard; add trip-health state machine; implement stale-fix/low-battery/offline states; notification privacy modes; accessibility and Dynamic Type pass; add UI tests for background interruption and recovery.

Exit criteria: usability review passes the five primary journeys; no silent failure state; accessibility checks pass.

### Sprint 4 — Sync hardening and release readiness (Feb 1–Feb 12, 2027)

Stories:

- As a user, optional sync is understandable, bounded, and revocable.
- As a maintainer, cloud conflicts and failures cannot overwrite data silently.
- As a release owner, security posture is repeatable and documented.

Tasks: choose protected CloudKit vs encrypted file sync; implement schema/version checks, conflict policy, retry/backoff, and redaction; threat-model review; dependency and secret scans; release entitlement audit; TestFlight pilot and rollback checklist.

Exit criteria: sync design approved; migration tested on clean and existing installs; release checklist complete; P1 risk register accepted or closed.

## Definition of done

Every story has tests, accessibility behavior, privacy impact notes, telemetry/redaction review, and a rollback path. No feature is considered complete if it requires silently broadening permissions or collecting more data than the user can see and delete.

## Decisions needed before Sprint 2

1. Keep the app account-free for core features? Recommended: yes.
2. Is cross-device history required for v1.0? Recommended: defer until protected sync and key recovery are designed.
3. Should arrival alerts reveal destination on the lock screen? Recommended default: no.
4. What is the default history retention period? Recommended: 30 days, configurable, with immediate delete.
