# ADR 0004: local history, retention, and CSV export

- Status: accepted
- Date: 2026-08-27

## Context

Rythra retains resource and per-application history locally for 7, 30, 90, or
unlimited days, supports CSV export, and must behave honestly during gaps and
storage pressure.

## Decision

Use agent-only GRDB/SQLite in WAL mode with transactional migrations, owner-only
permissions, corruption quarantine, and explicit recovery. Persist five-second
aggregates for 24 hours, one-minute aggregates through 30 days, and 15-minute
aggregates thereafter. Default retention is 30 days and the default cap is 1 GB.

## Acceptance criteria

- Retention reduction identifies deletion and requires confirmation before it happens.
- Gaps from sleep, pause, agent loss, or partial metrics remain queryable and visible.
- CSV export is cancellable, reports success/failure truthfully, and never blocks sampling indefinitely.
- Storage limits and write failures preserve readable existing history when possible.

## Consequences

CSV exports only the selected investigation scope with UTC timestamps, units,
aggregation, identity, availability, and gaps. Paths are not persisted.
