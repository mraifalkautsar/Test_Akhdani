import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import 'api_backend.dart';
import 'reimburse_repository.dart';

class SyncService {
  SyncService({
    required Connectivity connectivity,
    required ApiBackend backend,
    required ReimburseRepository repository,
  }) : this._(
         connectivity: connectivity,
         backend: backend,
         repository: repository,
       );

  SyncService._({
    required this._connectivity,
    required this._backend,
    required this._repository,
  });

  final Connectivity _connectivity;
  final ApiBackend _backend;
  final ReimburseRepository _repository;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  void start() {
    _subscription ??= _connectivity.onConnectivityChanged.listen((results) {
      if (_hasNetwork(results)) {
        syncPending();
      }
    });
    syncPending();
  }

  Future<bool> hasNetwork() async {
    final results = await _connectivity.checkConnectivity();
    return _hasNetwork(results);
  }

  Future<int> syncPending() async {
    if (!await hasNetwork()) {
      return 0;
    }

    final pending = await _repository.getPendingSync();
    var syncedCount = 0;
    for (final item in pending) {
      try {
        await _backend.submitReimburse(item);
        await _repository.markSynced(item.id);
        syncedCount++;
      } catch (_) {
        break;
      }
    }
    return syncedCount;
  }

  bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
