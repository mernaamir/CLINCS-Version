import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';

final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;

  @override
  Future<Result<ClinicAccount>> signIn({
    required String email,
    required String password,
  }) => guard(() async {
    final model = await _remote.signIn(email: email.trim(), password: password);
    return model.toEntity();
  });

  @override
  Future<Result<ClinicAccount>> register({
    required String clinicName,
    required String email,
    required String password,
  }) => guard(() async {
    final model = await _remote.register(
      clinicName: clinicName.trim(),
      email: email.trim(),
      password: password,
    );
    return model.toEntity();
  });

  @override
  Future<Result<void>> sendResetLink(String email) =>
      guard(() => _remote.sendResetLink(email.trim()));

  @override
  Future<Result<void>> changePassword({
    required String current,
    required String next,
  }) => guard(() => _remote.changePassword(current: current, next: next));

  @override
  Future<Result<ClinicAccount>> currentAccount() =>
      guard(() async => (await _remote.currentAccount()).toEntity());

  @override
  Future<Result<ClinicAccount>> changeEmail({
    required String email,
    required String current,
  }) => guard(
    () async => (await _remote.changeEmail(
      email: email.trim(),
      current: current,
    )).toEntity(),
  );

  @override
  Future<Result<void>> signOut() => guard(_remote.signOut);
}
