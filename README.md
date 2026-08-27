# Rythra

Rythra is a free, open-source, local-first macOS resource monitor that makes
current system pressure, the applications responsible for it, and historical
usage clear to everyday Apple-silicon Mac users.

Rythra is designed for direct distribution. It has no accounts, cloud sync,
subscriptions, paywalls, or telemetry by default. The working identity is
pending trademark clearance.

## Status

The product design is implementation-ready. The Flutter shell, versioned
contracts, and isolated native monitoring-agent foundation are in place.
Rythra is not yet ready for use on production Macs.

## Product principles

- Explain pressure with plain Low, Moderate, and High language plus exact values.
- Identify the leading application immediately; never rely on color alone.
- Treat unavailable, partial, paused, and historical-gap data honestly.
- Keep data on the Mac and ask explicitly before destructive work.
- Require confirmation before Force Quit, data deletion, agent removal, or update installation.
- Treat Network as system-only and Energy as conditional on a defensible measurement.

## Architecture

Rythra is a Flutter macOS application with small, audited native Swift
boundaries. Features own their domain, data, application, and presentation
code. Dependencies flow only from widget to focused controller to repository
to core or native adapter. See [the architecture guide](docs/architecture/architecture.md).

## Development

Flutter 3.47.1 at revision `6655482ec06e547f90abf8ae7590466f4415978d`
is the pinned development baseline. The bundled Dart SDK is 3.13.1.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test tool
dart format --output=none --set-exit-if-changed pigeons
dart run pigeon --input pigeons/monitor_api.dart
dart run tool/generate_tokens.dart --check
dart run tool/check_architecture.dart
flutter analyze --fatal-infos
flutter test
swift test --package-path macos/RythraMonitorAgent -Xswiftc -warnings-as-errors
flutter build macos --debug
flutter build macos --release
```

Private process observation, authenticated XPC, local history, menu-bar
integration, and direct-update distribution each retain explicit release gates.
Rythra ships no root daemon or privileged helper in v1.

## Contributing and security

Read [CONTRIBUTING.md](CONTRIBUTING.md) before contributing. Report security
issues privately as described in [SECURITY.md](SECURITY.md); do not file them
in public issues.

Rythra is licensed under the [Apache License 2.0](LICENSE).
