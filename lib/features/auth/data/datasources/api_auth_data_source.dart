import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/network/api_session.dart';
import 'package:urclinic_clinic_app/core/network/clinic_api.dart';
import 'package:urclinic_clinic_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/auth/data/models/clinic_account_model.dart';

final class ApiAuthDataSource implements AuthRemoteDataSource {
  const ApiAuthDataSource(this._api, this._session);

  final ClinicApi _api;
  final ApiSession _session;

  @override
  Future<ClinicAccountModel> signIn({
    required String email,
    required String password,
  }) async {
    final Map<String, Object?>? response;
    try {
      response = await _api.request<Map<String, Object?>>(
        '/login',
        method: 'POST',
        authenticated: false,
        data: {'email': email, 'password': password},
      );
    } on ApiException catch (error) {
      if (error.statusCode == 403 && error.message == 'clinic_pending') {
        // The error has no account payload. The form provides the email.
        return ClinicAccountModel(
          email: email,
          clinicName: '',
          status: 'pending',
        );
      }
      rethrow;
    }
    if (response case {
      'token': final String token,
      'account': final Map<String, Object?> account,
    } when token.trim().isNotEmpty) {
      final model = ClinicAccountModel.fromApi(account);
      if (model.status != 'approved') {
        throw const ApiException(statusCode: 403);
      }
      await _session.start(token);
      return model;
    }
    throw const FormatException('Invalid clinic login response');
  }

  @override
  Future<void> signOut() async {
    final credential = _session.credential;
    if (credential == null) return;
    try {
      await _api.request<void>(
        '/logout',
        method: 'POST',
        expireOnUnauthorized: false,
      );
    } finally {
      if (identical(_session.credential, credential)) await _session.clear();
    }
  }

  @override
  Future<ClinicAccountModel> register({
    required String clinicName,
    required String email,
    required String password,
  }) async {
    final response = await _api.request<Map<String, Object?>>(
      '/register',
      method: 'POST',
      authenticated: false,
      data: {'clinicName': clinicName, 'email': email, 'password': password},
    );
    if (response == null) {
      throw const FormatException('Missing clinic registration response');
    }
    return ClinicAccountModel.fromApi(response);
  }

  @override
  Future<void> sendResetLink(String email) async {
    await _api.request<void>(
      '/password/forgot',
      method: 'POST',
      authenticated: false,
      data: {'email': email},
    );
  }

  @override
  Future<void> changePassword({
    required String current,
    required String next,
  }) async {
    await _updateAccount('/account/password', {
      'currentPassword': current,
      'password': next,
    });
  }

  @override
  Future<ClinicAccountModel> currentAccount() async {
    final credential = _session.credential;
    final account = await _readAccount();
    if (!identical(credential, _session.credential)) {
      throw const ApiException(statusCode: 401);
    }
    return ClinicAccountModel.fromApi(account);
  }

  @override
  Future<ClinicAccountModel> changeEmail({
    required String email,
    required String current,
  }) => _updateAccount('/account/email', {
    'email': email,
    'currentPassword': current,
  });

  Future<Map<String, Object?>> _readAccount() async =>
      await _api.request<Map<String, Object?>>('/me', method: 'GET') ??
      (throw const FormatException('Missing clinic account'));

  Future<ClinicAccountModel> _updateAccount(
    String path,
    Map<String, Object?> fields,
  ) async {
    final credential = _session.credential;
    void checkSession() {
      if (credential == null || !identical(_session.credential, credential)) {
        throw const ApiException(statusCode: 401);
      }
    }

    Future<ClinicAccountModel> update() async {
      checkSession();
      final account = await _readAccount();
      checkSession();
      if (account case {
        'updatedAt': final String updatedAt,
      } when updatedAt.isNotEmpty) {
        final response = await _api.request<Map<String, Object?>>(
          path,
          method: 'PUT',
          data: {...fields, 'updatedAt': updatedAt},
        );
        checkSession();
        if (response != null) return ClinicAccountModel.fromApi(response);
        throw const FormatException('Missing updated clinic account');
      }
      throw const FormatException('Missing clinic account revision');
    }

    try {
      return await update();
    } on ApiException catch (error) {
      if (error.statusCode != 409 || (error.message ?? error.code) != 'stale') {
        rethrow;
      }
      return update();
    }
  }
}
