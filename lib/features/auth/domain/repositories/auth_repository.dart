import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';

/// Sign-in, registration and password reset for the clinic account
/// (CM-ACC-01…06). Never throws: every call returns a [Result].
abstract interface class AuthRepository {
  /// Wrong email or password is an `UnauthorizedFailure`. A pending
  /// account signs in and comes back with [AccountStatus.pending] (R60).
  Future<Result<ClinicAccount>> signIn({
    required String email,
    required String password,
  });

  /// Sends the registration request to the admin (R36). The account
  /// comes back pending.
  Future<Result<ClinicAccount>> register({
    required String clinicName,
    required String email,
    required String password,
  });

  /// Emails a reset link. Succeeds whether or not the email is registered,
  /// so the answer never reveals an account (canvas ForgotPassword).
  Future<Result<void>> sendResetLink(String email);

  /// «تغيير كلمة المرور» (R35). A wrong current password is a
  /// `ValidationFailure` with the field `current` (never a 401, which
  /// would end the session).
  Future<Result<void>> changePassword({
    required String current,
    required String next,
  });

  Future<Result<ClinicAccount>> currentAccount();

  Future<Result<ClinicAccount>> changeEmail({
    required String email,
    required String current,
  });

  Future<Result<void>> signOut();
}
