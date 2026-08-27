# ADR 0003: non-root monitoring agent and authenticated XPC

- Status: accepted
- Implementation: contract foundation only; registration and authenticated XPC remain release-gated
- Date: 2026-08-27

## Context

Sampling, history, alerts, notifications, and the menu bar must continue when
the Flutter window is closed. The agent holds sensitive local history and must
not trust every same-user process.

## Decision

Ship one signed, non-root, per-user Swift monitoring agent registered with
`SMAppService`. The agent owns sampling, SQLite, alerts, notifications, and
`NSStatusItem`. The Flutter host launches on demand. Authenticated XPC validates
the audit token, signing identity, Team ID, exact bundle identifier, and
protocol version. Pigeon owns generated Dart/Swift host bindings; Codable owns
the XPC payload. No API accepts shell commands, arbitrary paths, raw SQL, or
generic process-control requests.

## Acceptance criteria

- Registration, restart, failure, permission loss, and removal are proven on a clean Mac.
- Unauthorized, malformed, mismatched-version, and incorrectly signed clients are rejected.
- Closing the window leaves the agent running; explicit Quit stops UI and agent without changing Launch at Login.
- Pause stops sampling, persistence, and alert evaluation and records a history gap.
- App and agent update atomically without stranding an incompatible version.

## Consequences

Rythra ships no root daemon or privileged helper in v1. Agent identity checks
and update coordination require an independent security review before beta.
