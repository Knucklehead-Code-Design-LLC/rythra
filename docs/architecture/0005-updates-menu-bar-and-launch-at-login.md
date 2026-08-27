# ADR 0005: updates, menu bar, and launch at login

- Status: accepted
- Date: 2026-08-27

## Context

Rythra requires a menu-bar surface, optional launch at login, automatic update
checks with explicit install approval, and a clear app/window lifecycle.

## Decision

The native agent owns `NSStatusItem`, notifications, and launch-at-login.
Sparkle uses signed stable and opt-in beta feeds, packages UI and agent
atomically, and always requires explicit install approval. Closing a window
keeps monitoring active; explicit Quit stops the UI and agent.

## Acceptance criteria

- Every menu action has a predictable app or system-handoff result and keyboard access.
- Launch-at-login reflects OS truth and can be changed safely.
- Update checks work offline without affecting monitoring; installation never starts without approval.
- Available, downloading, ready, failed, retry, and restart-required states are testable.

## Consequences

Offline affects update checks and external links only. Update signatures,
database migration, coordinated restart, and rollback are beta release gates.
