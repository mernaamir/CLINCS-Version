import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/connectivity/connectivity_monitor.dart';

/// `true` while the phone can reach the network.
final class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(ConnectivityMonitor monitor) : super(monitor.isOnline) {
    _subscription = monitor.changes.listen(emit);
  }

  late final StreamSubscription<bool> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
