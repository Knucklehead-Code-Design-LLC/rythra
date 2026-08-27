# ADR 0001: macOS support and direct distribution

- Status: accepted
- Date: 2026-08-27

## Context

Rythra targets Apple-silicon Macs running macOS 15 or later and needs
application-control capabilities that conflict with Mac App Store sandboxing.

## Decision

Distribute a hardened, signed, notarized DMG directly. macOS 15 is the support
floor. Remote crash collection is deferred; users may create a scrubbed local
support bundle. Homebrew Cask follows only after direct releases are stable.

## Acceptance criteria

- A clean Mac can install, launch, update, and remove Rythra without manual unsigned-code workarounds.
- The application reports unsupported macOS honestly before unsupported APIs run.
- Distribution documentation and CI/release checks match the adopted versions.

## Consequences

The application is not sandboxed and ships no root daemon. Release automation
must verify signing, notarization, minimum OS, update feed, and entitlements.
