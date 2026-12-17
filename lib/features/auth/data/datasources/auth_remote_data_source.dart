import 'package:urclinic_clinic_app/features/auth/data/models/clinic_account_model.dart';

/// Auth operations used by the repository. Errors are `AppException`s.
abstract interface class AuthRemoteDataSource {
  Future<ClinicAccountModel> signIn({
    required String email,
    required String password,
  });

  Future<ClinicAccountModel> register({
    required String clinicName,
    required String email,
    required String password,
  });

  Future<void> sendResetLink(String email);

  Future<void> changePassword({required String current, required String next});

  Future<ClinicAccountModel> currentAccount();

  Future<ClinicAccountModel> changeEmail({
    required String email,
    required String current,
  });

  Future<void> signOut();
}
