# TravelAssist security and privacy threat model

Reviewed: 2026-12-15

## Scope and assumptions

TravelAssist is a local-first iOS app that reads location while a user previews a route or runs an active trip. Optional iCloud sync stores user-controlled history, journey plans, and GPX files. There is no production account or TravelAssist-operated backend in the current design.

The model protects against accidental disclosure, malicious imported metadata, compromised cloud files, notification shoulder-surfing, and unsafe permission expansion. A jailbroken device is not treated as a security boundary; platform protections and user-visible warnings must not be replaced by heuristic blocking.

## Assets

| Asset | Sensitivity | Current storage/transport | Required control |
|---|---|---|---|
| Current and historical coordinates | High | In-memory, local history, optional iCloud history | Minimize retention, authenticated encryption, explicit sync, delete/export |
| Destination names and planned trips | High | Local defaults/repository, optional iCloud plan sync, notifications | Lock-screen redaction by default, validation, encrypted sync |
| GPX route files | High | App Support, optional iCloud Documents | Authenticated encryption, file protection, safe filenames |
| Encryption key | Critical | Keychain | Access-control policy, rotation/recovery design, delete on local purge |
| Notification content | Medium/High | Apple notification system | Generic copy by default, explicit opt-in for sensitive previews |
| Voice audio/transcripts | High | In-memory speech session | Request only on use, stop and release audio session, no persistence |
| Widget/live activity state | Medium | App Group shared storage | Share minimum needed fields, redact destination details |

## Trust boundaries and flows

1. User and iOS permission services → app: permissions are granted or denied by the OS; the app must explain purpose before requesting them.
2. Core Location/MapKit/WeatherKit → app: external framework responses are untrusted input; validate coordinates, timestamps, accuracy, and payload sizes.
3. Imported GPX/document provider → app storage: filenames and XML are untrusted; validate leaf names, parse defensively, and fail closed on unsupported crypto envelopes.
4. App → iCloud Documents: data leaves the device only when the user enables the relevant sync category; payloads must be authenticated/encrypted and versioned.
5. App → notifications/widgets/live activities: treat content as potentially visible to other people; redact sensitive fields unless explicitly enabled.

## Threat register

| ID | Threat | Impact | Mitigation/status |
|---|---|---|---|
| T-01 | A synced filename escapes its intended directory | Read/write arbitrary app-accessible paths | Mitigated with leaf-name validation for local and iCloud GPX paths; regression tests added |
| T-02 | Unknown encrypted bytes are interpreted as plaintext | Integrity/confidentiality downgrade | Mitigated; unknown envelopes fail closed, with explicit legacy XML/JSON migration paths |
| T-03 | iCloud history or journey plan is readable as raw JSON | Location and destination disclosure | New writes are authenticated/encrypted; legacy reads are migration-only. Protected sync redesign remains a release gate |
| T-04 | Lock-screen notification reveals destination | Shoulder-surfing/privacy harm | Mitigated by generic notification copy by default and an explicit opt-in setting |
| T-05 | Permission prompt appears before user intent | Unexpected tracking and lower consent quality | Splash no longer requests location; route/trip actions own the permission request |
| T-06 | Fake call impersonates a caller or support service | Deception, social engineering, App Store risk | Full-screen fake-call UI and impersonating copy removed; transparent Trip Alert dialog used |
| T-07 | Stale GPS produces false confidence | Missed arrival or unsafe decisions | Active-trip view warns after two minutes without a fresh snapshot; low-battery/offline states remain planned |
| T-08 | Delete action leaves cloud copies | User believes sensitive data is gone | UI now says local deletion and states iCloud copies are not removed; cloud deletion workflow remains planned |
| T-09 | Debug/test authentication reaches production UI | Unauthorized access or false security signal | Unused random login path removed; no account flow is shipped until a real identity design exists |
| T-10 | Overbroad capability enables unnecessary background work | Battery/privacy/review risk | Unused `processing` background mode removed; remaining capabilities need release audit |
| T-11 | Recent destinations are exposed in local preferences | Names and coordinates can leak through an unprotected defaults snapshot | New writes use authenticated encryption; legacy JSON is read only for migration |
| T-12 | iCloud GPX coordination errors are silently swallowed | A failed upload/download can be mistaken for a successful, trusted sync | GPX sync now throws on coordination, read, or write failure so the last known-good local file is retained |
| T-13 | Widget/app-group payload exposes destination details | Lock-screen widgets and shared defaults contained planned-trip titles and coordinates | Widget sync now redacts titles and coordinates by default; existing sensitive notification setting is explicit opt-in |
| T-14 | Project regeneration drops or changes capabilities | XcodeGen source did not reference the checked-in plist/entitlement files and used different target identifiers | XcodeGen spec now points to the canonical app/widget plists, entitlements, IDs, and source path |
| T-15 | Malformed or oversized GPX consumes resources or injects invalid coordinates | Parser accepted arbitrary finite/range-invalid values and ignored XML parse failure | GPX parsing now bounds input/point count, validates coordinate ranges, and rejects failed XML parses |
| T-16 | Security fixes regress without repeatable verification | Local simulator service is unavailable in the current environment and CI had no workflow | Added least-privilege macOS CI for pull requests and main-branch pushes |
| T-17 | Platform privacy declarations drift from runtime storage | App and widget use UserDefaults/app-group storage without checked-in privacy manifests | Added app/widget privacy manifests declaring no tracking/collection and the required UserDefaults reason |

## Release gates

- Every high-sensitivity data flow has an owner, retention period, and user-facing control.
- No raw coordinates, GPX contents, tokens, or transcripts appear in logs or analytics.
- Sync payloads have authenticated encryption, schema/version checks, size limits, conflict policy, retry/backoff, and deletion semantics.
- All imports validate filenames, coordinates, timestamps, identifiers, and payload sizes.
- Permission-denied, approximate-location, offline, stale-location, low-battery, migration, export, and delete flows have automated coverage.
- A clean-install build and an upgrade-from-existing-data build pass on a pinned iOS simulator/device matrix.
- App Store entitlement and privacy-manifest review is completed before TestFlight promotion.
