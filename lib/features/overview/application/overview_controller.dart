import 'package:flutter/foundation.dart';

import '../data/overview_repository.dart';
import '../domain/overview_snapshot.dart';

enum OverviewLoadState { idle, loading, ready, failed }

final class OverviewController extends ChangeNotifier {
  factory OverviewController({required OverviewRepository repository}) =>
      OverviewController._(repository);

  OverviewController._(this._repository);

  final OverviewRepository _repository;
  OverviewLoadState _state = OverviewLoadState.idle;
  OverviewSnapshot? _snapshot;
  Object? _error;
  int _requestEpoch = 0;
  bool _isDisposed = false;

  OverviewLoadState get state => _state;
  OverviewSnapshot? get snapshot => _snapshot;
  Object? get error => _error;

  Future<void> load() async {
    if (_isDisposed) {
      return;
    }
    final requestEpoch = ++_requestEpoch;
    _state = OverviewLoadState.loading;
    _error = null;
    notifyListeners();
    try {
      final nextSnapshot = await _repository.loadSnapshot();
      if (_isStale(requestEpoch)) {
        return;
      }
      _snapshot = nextSnapshot;
      _state = OverviewLoadState.ready;
    } on Object catch (error) {
      if (_isStale(requestEpoch)) {
        return;
      }
      _error = error;
      _state = OverviewLoadState.failed;
    }
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  void invalidatePendingRequests() {
    _requestEpoch++;
  }

  bool _isStale(int requestEpoch) =>
      _isDisposed || requestEpoch != _requestEpoch;

  @override
  void dispose() {
    _isDisposed = true;
    invalidatePendingRequests();
    super.dispose();
  }
}
