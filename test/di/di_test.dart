import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/di.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/forgot_password/cubit/forgot_password_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/register/cubit/register_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/cubit/sign_in_cubit.dart';

void main() {
  tearDown(() => sl.reset());

  test('configureDependencies resolves every registration', () async {
    await configureDependencies();

    expect(sl<Clock>(), isA<KuwaitClock>());
    // The auth graph resolves its data source from APP_ENV at runtime, so
    // only its registrations are checked here.
    expect(sl.isRegistered<AuthRepository>(), isTrue);
    expect(sl.isRegistered<SessionCubit>(), isTrue);
    expect(sl.isRegistered<SignInCubit>(), isTrue);
    expect(sl.isRegistered<RegisterCubit>(), isTrue);
    expect(sl.isRegistered<ForgotPasswordCubit>(), isTrue);
  });
}
