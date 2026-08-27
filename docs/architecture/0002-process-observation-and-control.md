# ADR 0002: process observation and safe control

- Status: accepted
- Date: 2026-08-27

## Context

Rythra shows public system metrics and capability-probed application metrics,
groups recognizable applications, and provides safe AppKit application actions.

## Decision

Use public APIs for system CPU, memory pressure/bytes, thermal state, and total
Network rates. Isolate private `libproc` sampling for per-app CPU, memory, disk,
conditional Energy, and Beta process detail. Per-app Network is always
unavailable. Failures enter explicit unavailable or system-only safe modes.

## Acceptance criteria

- A native spike measures every claimed metric on supported macOS versions or returns an explicit unavailable state.
- Process identity survives PID reuse and application grouping is explainable.
- Normal actions remain direct; Force Quit always requires the unsaved-work warning.
- No Flutter screen issues a raw process request; protected/system targets are blocked natively.

## Consequences

Private metrics remain an accepted compatibility risk and must be probed and
tested on every supported macOS release. Arbitrary-process control is excluded.
