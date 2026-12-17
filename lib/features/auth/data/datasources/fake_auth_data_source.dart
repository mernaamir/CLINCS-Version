import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/auth/data/models/clinic_account_model.dart';

/// Mock auth from `assets/mock/auth.json`: one approved clinic and one
/// waiting for approval. New registrations live in memory until restart.
final class FakeAuthDataSource implements AuthRemoteDataSource {
  FakeAuthDataSource({
    AssetBundle? bundle,
    this.latency = const Duration(milliseconds: 600),
  }) : _bundle = bundle ?? rootBundle;

  static const asset = 'assets/mock/auth.json';

  final AssetBundle _bundle;

  /// A short wait so the sending state can be seen.
  final Duration latency;

  List<_Account>? _accounts;

  Future<List<_Account>> _load() async {
    if (_accounts != null) return _accounts!;
    final json =
        jsonDecode(await _bundle.loadString(asset)) as Map<String, Object?>;
    return _accounts = [
      for (final raw in json['accounts']! as List<Object?>)
        _Account(
          ClinicAccountModel.fromJson(raw! as Map<String, Object?>),
          (raw as Map<String, Object?>)['password']! as String,
        ),
    ];
  }

  Future<void> _wait() => Future<void>.delayed(latency);

  static String _key(String email) => email.trim().toLowerCase();

  @override
  Future<ClinicAccountModel> signIn({
    required String email,
    required String password,
  }) async {
    final accounts = await _load();
    await _wait();
    for (final account in accounts) {
      if (_key(account.model.email) == _key(email) &&
          account.password == password) {
        _signedIn = account;
        return account.model;
      }
    }
    // ASSUMPTION(api): wrong credentials answer 401.
    throw const ApiException(statusCode: 401, code: 'invalid_credentials');
  }

  @override
  Future<ClinicAccountModel> register({
    required String clinicName,
    required String email,
    required String password,
  }) async {
    final accounts = await _load();
    await _wait();
    if (accounts.any((a) => _key(a.model.email) == _key(email))) {
      // ASSUMPTION(api): an email already registered answers 409.
      throw const ApiException(statusCode: 409, code: 'email_taken');
    }
    final model = ClinicAccountModel(
      email: email.trim(),
      clinicName: clinicName.trim(),
      status: 'pending',
    );
    accounts.add(_Account(model, password));
    return model;
  }

  /// The account that signed in last: the one a password change is for.
  _Account? _signedIn;

  @override
  Future<void> changePassword({
    required String current,
    required String next,
  }) async {
    final account = await _accountWithPassword(current);
    account.password = next;
  }

  @override
  Future<ClinicAccountModel> currentAccount() async {
    await _wait();
    return _requireAccount().model;
  }

  @override
  Future<ClinicAccountModel> changeEmail({
    required String email,
    required String current,
  }) async {
    final account = await _accountWithPassword(current);
    final accounts = await _load();
    if (accounts.any(
      (entry) => entry != account && _key(entry.model.email) == _key(email),
    )) {
      throw const ApiException(statusCode: 422, code: 'email_taken');
    }
    return account.model = ClinicAccountModel(
      email: email,
      clinicName: account.model.clinicName,
      status: account.model.status,
    );
  }

  Future<_Account> _accountWithPassword(String current) async {
    await _load();
    await _wait();
    final account = _requireAccount();
    if (account.password != current) {
      // ASSUMPTION(api): a wrong current password answers 422, not 401.
      throw const ApiException(
        statusCode: 422,
        code: 'password_invalid',
        fieldCodes: {
          'current': ['wrong'],
        },
      );
    }
    return account;
  }

  _Account _requireAccount() =>
      _signedIn ??
      (throw const ApiException(statusCode: 401, code: 'session_expired'));

  @override
  Future<void> sendResetLink(String email) => _wait();

  @override
  Future<void> signOut() async => _signedIn = null;
}

final class _Account {
  _Account(this.model, this.password);

  ClinicAccountModel model;
  String password;
}
