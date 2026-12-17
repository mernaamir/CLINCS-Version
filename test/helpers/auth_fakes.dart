import 'dart:convert';

import 'package:mocktail/mocktail.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';

import 'disk_asset_bundle.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

const approvedAccount = ClinicAccount(
  email: 'info@alnoordental.com.kw',
  clinicName: 'عيادة النور للأسنان',
  status: AccountStatus.approved,
);

const pendingAccount = ClinicAccount(
  email: 'reception@alshifa-clinic.com.kw',
  clinicName: 'مجمع الشفاء الطبي',
  status: AccountStatus.pending,
);

/// Keeps auth tests independent of the local accounts file.
class AuthTestAssetBundle extends DiskAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key != 'assets/mock/auth.json') {
      return super.loadString(key, cache: cache);
    }
    return jsonEncode({
      'accounts': [
        for (final (account, password) in [
          (approvedAccount, 'Alnoor@2026'),
          (pendingAccount, 'Shifa@2026'),
        ])
          {
            'email': account.email,
            'password': password,
            'clinic_name': account.clinicName,
            'status': account.status.name,
          },
      ],
    });
  }
}

/// A session already signed in, for screens behind sign-in.
SessionCubit signedInSession() =>
    SessionCubit(MockAuthRepository())..signedIn(approvedAccount);
