import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rythra/features/overview/application/overview_controller.dart';
import 'package:rythra/features/overview/data/overview_repository.dart';
import 'package:rythra/features/overview/domain/overview_snapshot.dart';

void main() {
  test('load publishes ready state and snapshot', () async {
    final repository = _CompletingRepository();
    final controller = OverviewController(repository: repository);
    final load = controller.load();

    expect(controller.state, OverviewLoadState.loading);

    repository.complete(_snapshot('Safari'));
    await load;

    expect(controller.state, OverviewLoadState.ready);
    expect(controller.snapshot?.heaviestApplication, 'Safari');
  });

  test('stale completion cannot replace a newer request', () async {
    final repository = _QueuedRepository();
    final controller = OverviewController(repository: repository);
    final firstLoad = controller.load();
    final secondLoad = controller.load();

    repository.completeAt(1, _snapshot('Xcode'));
    await secondLoad;
    repository.completeAt(0, _snapshot('Safari'));
    await firstLoad;

    expect(controller.snapshot?.heaviestApplication, 'Xcode');
  });

  test('initial failure publishes the error without inventing data', () async {
    final repository = _CompletingRepository();
    final controller = OverviewController(repository: repository);
    final load = controller.load();

    repository.fail(StateError('Agent unavailable'));
    await load;

    expect(controller.state, OverviewLoadState.failed);
    expect(controller.snapshot, isNull);
    expect(controller.error, isA<StateError>());
  });

  test('refresh failure retains the last good snapshot', () async {
    final repository = _QueuedRepository();
    final controller = OverviewController(repository: repository);
    final initialLoad = controller.load();
    repository.completeAt(0, _snapshot('Safari'));
    await initialLoad;

    final refresh = controller.load();
    repository.failAt(1, StateError('Refresh failed'));
    await refresh;

    expect(controller.state, OverviewLoadState.failed);
    expect(controller.snapshot?.heaviestApplication, 'Safari');
    expect(controller.error, isA<StateError>());
  });

  test('completion after disposal is ignored', () async {
    final repository = _CompletingRepository();
    final controller = OverviewController(repository: repository);
    final load = controller.load();

    controller.dispose();
    repository.complete(_snapshot('Safari'));
    await load;

    expect(controller.snapshot, isNull);
  });
}

OverviewSnapshot _snapshot(String appName) => OverviewSnapshot(
  capturedAt: DateTime.utc(2026, 8, 27),
  overallPressure: PressureLevel.low,
  pressureExplanation: '$appName is the current contributor.',
  metrics: const <OverviewMetric>[],
  heaviestApplication: appName,
);

final class _CompletingRepository implements OverviewRepository {
  final Completer<OverviewSnapshot> _completer = Completer<OverviewSnapshot>();

  void complete(OverviewSnapshot snapshot) => _completer.complete(snapshot);

  void fail(Object error) => _completer.completeError(error);

  @override
  Future<OverviewSnapshot> loadSnapshot() => _completer.future;
}

final class _QueuedRepository implements OverviewRepository {
  final List<Completer<OverviewSnapshot>> _completers =
      <Completer<OverviewSnapshot>>[];

  void completeAt(int index, OverviewSnapshot snapshot) {
    _completers[index].complete(snapshot);
  }

  void failAt(int index, Object error) {
    _completers[index].completeError(error);
  }

  @override
  Future<OverviewSnapshot> loadSnapshot() {
    final completer = Completer<OverviewSnapshot>();
    _completers.add(completer);
    return completer.future;
  }
}
