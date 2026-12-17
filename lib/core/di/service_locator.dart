import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/core/config/app_config.dart';
import 'package:urclinic_clinic_app/core/connectivity/connectivity_cubit.dart';
import 'package:urclinic_clinic_app/core/connectivity/connectivity_monitor.dart';
import 'package:urclinic_clinic_app/core/network/api_dio.dart';
import 'package:urclinic_clinic_app/core/network/api_session.dart';
import 'package:urclinic_clinic_app/core/network/clinic_api.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';

/// The app's single service locator.
final sl = GetIt.instance;

/// Registrations every feature may rely on. Features add theirs through
/// `register<Feature>Dependencies` in `app/di.dart`.
Future<void> setupCoreDependencies(GetIt sl) async {
  sl
    ..registerLazySingleton<Clock>(() => const KuwaitClock())
    // The phone's own network state, also when the data is mock: it does
    // not depend on the backend.
    ..registerLazySingleton<ConnectivityMonitor>(DeviceConnectivityMonitor.new)
    ..registerFactory<ConnectivityCubit>(
      () => ConnectivityCubit(sl<ConnectivityMonitor>()),
    )
    ..registerLazySingleton<Dio>(
      () => createApiDio(AppConfig.baseUrl),
      dispose: (dio) => dio.close(force: true),
    )
    ..registerLazySingleton<ApiSession>(
      () =>
          ApiSession(const FlutterSecureStorage(), baseUrl: AppConfig.baseUrl),
      dispose: (session) => session.close(),
    )
    ..registerLazySingleton<ClinicApi>(() => ClinicApi(sl(), sl()));
}
