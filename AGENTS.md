# Engineering Standards

Treat every change as production work. Make the smallest coherent change that
fully handles the requested behavior and preserves unrelated work.

## Working method

1. Inspect the relevant architecture, public APIs, tests, and conventions.
2. Reuse an existing conceptual owner; do not create duplicate abstractions.
3. Put code in the narrowest owner of the concept.
4. Add tests for observable behavior and important failure paths.
5. Run formatting, analysis, relevant tests, and build checks.
6. Review the complete diff before finishing.

Do not make superficial cleanup-only churn. Do not create vague `helpers`,
`common`, `misc`, or catch-all `utils` modules.

## Architecture and state

- Dependencies flow only: widget -> focused controller -> feature repository -> core/native adapter.
- Features own domain, data, application, and presentation code. `core` owns
  only genuinely cross-feature capabilities; `app` owns composition, lifecycle,
  shell navigation, and workspace-level coordination.
- Use SDK `ChangeNotifier` and `AnimatedBuilder` for long-lived state unless an
  accepted architecture decision changes that policy. Do not introduce a state
  management package, service locator, or code generator by convenience.
- Controllers own validation, async sequencing, duplicate-action guards,
  stale-response protection, and disposal. Preserve usable last-known data
  when a refresh fails.
- Keep filtering, sorting, ranking, status derivation, and alert policy in
  immutable domain-named models/functions, not in large widgets.
- Model `available`, `partial`, `unavailable`, `paused`, `unknown`, and
  `history gap` distinctly. Never use a placeholder, zero, or inferred value
  to make incomplete macOS data appear precise.

## Native macOS boundaries

- Keep each MethodChannel/XPC boundary small, named by its feature, typed,
  validated on both sides, and covered by contract tests.
- Flutter presentation code must not make native authorization decisions.
  Native adapters return truthful capability and failure states.
- Force Quit, deletion, monitoring-agent removal, retention reduction, and update
  installation always require explicit confirmation. Normal Quit, Relaunch,
  and other non-destructive actions do not.
- Do not make the sandbox, entitlement, agent, process-observation, update,
  or history-store strategy more permissive without an accepted ADR and a
  native feasibility test.

## Readability and contracts

- Prefer named intermediate values, early returns, and sequential guard clauses.
- Keep valid domain models valid by construction; invalid test input stays raw
  and crosses the actual validation boundary.
- Resolve async work into a named result before using it for control flow.
- Comments explain constraints, external behavior, or non-obvious tradeoffs;
  improve names and control flow instead of narrating code.

## Tests

- Tests prove behavior, not implementation details or mock configuration.
- Mirror production ownership under `test/app`, `test/core`, and
  `test/features/<feature>`.
- Use deterministic, complete builders (`buildX(overrides)`) for reusable valid
  data. Keep mutable defaults fresh. Name plain-data builders, fakes, stateful
  scenarios, and widget harnesses differently.
- Use controlled clocks, completers, and fakes instead of wall-clock delays.
- Cover happy paths, boundaries, unavailable data, authorization, failures,
  destructive confirmations, and ordering/concurrency risks.

## Completion

Run the applicable commands below and report exact commands and omissions:

```sh
dart format --output=none --set-exit-if-changed lib test tool
dart format --output=none --set-exit-if-changed pigeons
dart run pigeon --input pigeons/monitor_api.dart
dart run tool/generate_tokens.dart --check
dart run tool/check_architecture.dart
flutter analyze --fatal-infos
flutter test
swift test --package-path macos/RythraMonitorAgent
flutter build macos --debug
flutter build macos --release
```

Do not commit, push, create pull requests, modify signing, or change external
systems unless explicitly requested.
