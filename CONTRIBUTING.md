# Contributing to Rythra

Thank you for helping build a clear, trustworthy macOS resource monitor.

## Before you start

Read [AGENTS.md](AGENTS.md) and [the architecture guide](docs/architecture/architecture.md).
Check the applicable feature owner before adding a new abstraction. Rythra is
feature-owned: widgets render state and forward intent; controllers coordinate;
repositories define data boundaries; native code stays behind narrow adapters.

## Development workflow

1. Keep a change narrowly scoped to one behavior or boundary.
2. Add or update deterministic tests with the production owner mirrored under `test/`.
3. Run:

   ```sh
   flutter pub get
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

4. Review the complete diff for data honesty, accessibility, keyboard use,
   component reuse, and accidental scope expansion.

## Product requirements

- Show exact values alongside Low, Moderate, or High language.
- Do not hide unavailable, partial, paused, or missing history behind an
  inferred value.
- Do not rely on color alone for status or chart meaning.
- Preserve native macOS handoffs where macOS owns the interaction.
- Force Quit and destructive changes need clear confirmation; non-destructive
  actions should remain direct.

## Native work

Changes involving process observation/control, the monitoring agent, XPC,
launch at login, local database retention, menu-bar behavior, signing,
notarization, or updates require the relevant ADR and native feasibility
coverage. Do not broaden entitlements or bypass authorization as a shortcut.

## Pull requests

Describe the user-visible behavior, tests run, and any macOS version or
permission assumptions. Never include process data, support bundles, personal
paths, signing materials, update keys, or other sensitive information.
