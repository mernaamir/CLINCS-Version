import 'package:get_it/get_it.dart';
import 'package:urclinic_clinic_app/core/network/api_session.dart';
import 'package:urclinic_clinic_app/features/auth/data/datasources/api_auth_data_source.dart';
import 'package:urclinic_clinic_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/cubit/register_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';

void registerAuthDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => ApiAuthDataSource(sl(), sl()),
    )
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    // The one exception to "Cubits are factories": the session is shared
    // by the router and every page.
    ..registerLazySingleton<SessionCubit>(() {
      final apiSession = sl<ApiSession>();
      return SessionCubit(
        sl(),
        hasSavedSession: apiSession.credential != null,
        sessionExpired: apiSession.expired,
      );
    }, dispose: (session) => session.close())
    ..registerFactory<SignInCubit>(() => SignInCubit(sl()))
    ..registerFactory<RegisterCubit>(() => RegisterCubit(sl()))
    ..registerFactory<ForgotPasswordCubit>(() => ForgotPasswordCubit(sl()));
}
