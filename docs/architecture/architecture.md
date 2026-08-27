# Rythra architecture

Rythra is a local-first Flutter application for macOS. It provides a clear,
honest view of resource pressure, the applications responsible for it, and
local history. It has no account, cloud sync, subscription, or paywall.

## Responsibility model

Each feature owns the smallest coherent set of domain, data, application, and
presentation code. Dependencies point in one direction:

```text
Widget -> focused controller -> feature repository -> core/native adapter
```

Widgets render state and forward intent. Controllers own validation, async
sequencing, duplicate-action guards, stale-result protection, and disposal.
Repositories translate a feature boundary into valid domain data. Core and
native adapters own macOS APIs, persistence, authorization boundaries, and typed
error mapping. UI code never issues raw native commands or treats an
unavailable metric as measured data.

`app/` owns the composition root, lifecycle, adaptive workspace, navigation,
and application-wide coordination. `core/presentation` contains only primitives
reused across feature boundaries. Feature-owned components, policies, and
formatting remain in their feature.

## Feature boundaries

| Feature | Owns |
| --- | --- |
| `onboarding` | Local-first explanation, permissions/handoffs, monitoring-agent setup progress, and interrupted setup recovery. |
| `monitoring` | Sampling lifecycle, system pressure, resource semantics, refresh/pause state, and capability availability. |
| `applications` | Application projection, grouping, filter/sort policy, Beta process detail, app detail, and safe application actions. |
| `history` | Local samples, retention, gaps, timeline/correlation projections, export, and destructive clear/retention changes. |
| `alerts` | Sustained-use policies, presets, thresholds, cooldown, snooze, exclusion, and response actions. |
| `menu_bar` | Status-item projection, resource selection, supported app attribution, pause/resume, and window-launch intent. |
| `settings` | General behavior, notification status, storage, privacy, local support bundles, appearance, agent state, and reset flows. |
| `updates` | Update checking and explicit approval/install state; it does not own updater transport until its ADR is accepted. |
| `core/platform` | Narrow typed native bridges; no business policy or broad platform utility surface. |

## Truthful data state

Resource values distinguish available, partial, unavailable, paused, unknown,
and history-gap states. A status label combines plain language (Low, Moderate,
High) with exact values where reported. Color augments labels and chart
encoding but never carries meaning alone. Refresh failure retains a last
successful result while exposing a retryable error; an initial failure has no
invented last-known value.

System Network is never attributed to an application. Energy is measured only
when a capability probe and conversion are defensible; otherwise it is
unavailable. Overall pressure is the worst sustained CPU, memory, thermal, or
disk severity. Network remains informational.

All filtering, ranking, sorting, correlation, and alert-threshold decisions
live in named domain policy. A single captured clock is used for each
time-sensitive pass.

## Native boundaries and feasibility gates

Rythra ships directly because cross-application control conflicts with Mac App
Store sandbox constraints. A non-root per-user monitoring agent owns sampling,
history, alerts, notifications, and the status item. Before beta, native spikes
must prove process observation/control capability, authenticated XPC, agent
lifecycle, local history under storage pressure, update signing/notarization,
and accessibility/performance under realistic refresh rates.

System-owned permission, file-picker, Finder, browser, and notification
authorization interactions are native handoffs. Force Quit, agent removal,
data deletion, retention reduction, and installation always require explicit
confirmation. Normal Quit, Relaunch, and other non-destructive actions remain
direct.

The binding decisions and acceptance criteria belong in ADRs 0001-0005. No
entitlement, agent, updater, or database dependency becomes a production
contract before its ADR is accepted.

## Testing and verification

Tests mirror production owners. Domain policy and repository decoding use unit
tests; controllers use deterministic fakes, captured clocks, and controlled
completers; widgets test visible states, focus, semantic labels, and keyboard
flows. Fixture-only preview/screenshot targets belong under `tool/` and reuse
production UI through deterministic repository injection.

The repository gates generated files, architecture boundaries, formatting,
strict static analysis, Flutter and Swift tests, and debug/release macOS builds
on every pull request and main-branch push.
