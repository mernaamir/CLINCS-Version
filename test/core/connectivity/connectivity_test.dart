import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/connectivity/connectivity_cubit.dart';
import 'package:urclinic_clinic_app/core/connectivity/connectivity_monitor.dart';

void main() {
  deviceTests();

  test('the mock starts online and says only what changed', () async {
    final monitor = MockConnectivityMonitor();
    expect(monitor.isOnline, isTrue);
    final seen = <bool>[];
    final sub = monitor.changes.listen(seen.add);
    monitor
      ..setOnline(online: true)
      ..setOnline(online: false)
      ..setOnline(online: false)
      ..setOnline(online: true);
    await Future<void>.delayed(Duration.zero);
    expect(seen, [false, true]);
    await sub.cancel();
  });

  test('the cubit follows the monitor and stops on close', () async {
    final monitor = MockConnectivityMonitor(online: false);
    final cubit = ConnectivityCubit(monitor);
    expect(cubit.state, isFalse);
    monitor.setOnline(online: true);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isTrue);
    await cubit.close();
    monitor.setOnline(online: false);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.isClosed, isTrue);
  });
}

final class _FakeConnectivity implements Connectivity {
  _FakeConnectivity(this.first);

  List<ConnectivityResult> first;
  // ignore: close_sinks
  final changes = StreamController<List<ConnectivityResult>>.broadcast();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => first;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;
}

void deviceTests() {
  group('the device monitor', () {
    test('starts online and reads the phone once', () async {
      final fake = _FakeConnectivity([ConnectivityResult.none]);
      final monitor = DeviceConnectivityMonitor(connectivity: fake);
      expect(monitor.isOnline, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(monitor.isOnline, isFalse);
      await monitor.dispose();
    });

    test(
      'any connected network is online, and it emits only changes',
      () async {
        final fake = _FakeConnectivity([ConnectivityResult.wifi]);
        final monitor = DeviceConnectivityMonitor(connectivity: fake);
        await Future<void>.delayed(Duration.zero);
        final seen = <bool>[];
        final sub = monitor.changes.listen(seen.add);
        fake.changes
          ..add([ConnectivityResult.none])
          ..add([ConnectivityResult.none])
          ..add([ConnectivityResult.mobile, ConnectivityResult.vpn])
          ..add([ConnectivityResult.wifi]);
        await Future<void>.delayed(Duration.zero);
        expect(seen, [false, true]);
        await sub.cancel();
        await monitor.dispose();
      },
    );

    test('a platform without an answer stays online', () async {
      final monitor = DeviceConnectivityMonitor(
        connectivity: _ThrowingConnectivity(),
      );
      await Future<void>.delayed(Duration.zero);
      expect(monitor.isOnline, isTrue);
      await monitor.dispose();
    });
  });
}

final class _ThrowingConnectivity implements Connectivity {
  @override
  Future<List<ConnectivityResult>> checkConnectivity() =>
      throw StateError('no plugin');

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      const Stream.empty();
}
