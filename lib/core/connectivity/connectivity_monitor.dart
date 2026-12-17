import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether the phone can reach the network (plan §8, offline bar).
///
/// The device one reads `connectivity_plus` (owner approved the package,
/// STATUS D-066); the mock serves tests. Nothing else in the app reads the
/// network state.
abstract interface class ConnectivityMonitor {
  bool get isOnline;

  /// Emits on every change, never the current value.
  Stream<bool> get changes;
}

/// Always online until a test or the gallery says otherwise.
final class MockConnectivityMonitor implements ConnectivityMonitor {
  MockConnectivityMonitor({bool online = true}) : _online = online;

  bool _online;
  final _changes = StreamController<bool>.broadcast();

  @override
  bool get isOnline => _online;

  @override
  Stream<bool> get changes => _changes.stream;

  void setOnline({required bool online}) {
    if (online == _online) return;
    _online = online;
    _changes.add(online);
  }
}

/// The phone's own network state, through `connectivity_plus`.
///
/// It says whether a network is connected, not whether the internet is
/// reachable behind it (a Wi-Fi with no uplink reads as online): the
/// screens still show `NetworkFailure` when a request fails (STATUS D-068).
/// It starts online, so a failed first read never shows a false bar.
final class DeviceConnectivityMonitor implements ConnectivityMonitor {
  DeviceConnectivityMonitor({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity() {
    _subscription = _connectivity.onConnectivityChanged.listen(
      _update,
      onError: (_) {},
    );
    unawaited(_read());
  }

  final Connectivity _connectivity;
  late final StreamSubscription<List<ConnectivityResult>> _subscription;
  final _changes = StreamController<bool>.broadcast();
  bool _online = true;

  @override
  bool get isOnline => _online;

  @override
  Stream<bool> get changes => _changes.stream;

  Future<void> _read() async {
    try {
      _update(await _connectivity.checkConnectivity());
    } on Object {
      // No platform answer (a test, an unsupported platform): stay online.
    }
  }

  void _update(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    if (online == _online) return;
    _online = online;
    _changes.add(online);
  }

  Future<void> dispose() async {
    await _subscription.cancel();
    await _changes.close();
  }
}
