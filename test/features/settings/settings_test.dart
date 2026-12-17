import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/auth/data/datasources/api_auth_data_source.dart';
import 'package:urclinic_clinic_app/features/auth/data/datasources/fake_auth_data_source.dart';
import 'package:urclinic_clinic_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/branches/data/datasources/fake_branch_data_source.dart';
import 'package:urclinic_clinic_app/features/branches/data/repositories/branch_repository_impl.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/settings/domain/services/settings_check.dart';
import 'package:urclinic_clinic_app/features/settings/presentation/cubit/settings_cubit.dart';

import '../../helpers/disk_asset_bundle.dart';
import '../../helpers/fake_http.dart';
import '../../helpers/shell_fakes.dart';

/// «الإعدادات» (phase 10): the clinic's name, the password and the
/// freeze and delete requests, on the mock clinic. Hawalli is published.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('checks', () {
    test('both names are required, whitespace is empty', () {
      expect(nameGaps('عيادة', 'Clinic'), isEmpty);
      expect(nameGaps('  ', 'Clinic'), {
        SettingsField.nameAr: SettingsGap.required,
      });
      expect(nameGaps('', ' '), {
        SettingsField.nameAr: SettingsGap.required,
        SettingsField.nameEn: SettingsGap.required,
      });
    });

    test('the password needs all three fields and a matching confirm', () {
      expect(
        passwordGaps(current: 'a', next: 'password', confirm: 'password'),
        isEmpty,
      );
      expect(passwordGaps(current: '', next: '', confirm: ''), {
        SettingsField.current: SettingsGap.required,
        SettingsField.next: SettingsGap.required,
        SettingsField.confirm: SettingsGap.required,
      });
      expect(
        passwordGaps(current: 'a', next: 'password', confirm: 'wrong-confirm'),
        {SettingsField.confirm: SettingsGap.mismatch},
      );
    });

    test('new passwords must contain 8 to 72 characters', () {
      for (final password in ['abcdefg', 'a' * 73]) {
        expect(
          passwordGaps(current: 'old', next: password, confirm: password),
          {SettingsField.next: SettingsGap.length},
        );
      }
    });
  });

  test(
    'password update refreshes a stale account revision and retains the token',
    () async {
      var revision = 1;
      final adapter = FakeHttpAdapter((request) {
        final account = {
          'email': 'clinic@example.test',
          'status': 'approved',
          'name': {'ar': 'Clinic', 'en': 'Clinic'},
          'updatedAt': 'account-$revision',
        };
        if (request.path == '/me') return jsonResponse(200, account);
        expect(request.method, 'PUT');
        expect(request.path, '/account/password');
        expect(request.data, {
          'currentPassword': 'old-password',
          'password': 'new-password',
          'updatedAt': 'account-$revision',
        });
        if (revision++ == 1) return jsonResponse(409, {'message': 'stale'});
        return jsonResponse(200, account);
      });
      final (api, session) = await signedInApi(adapter);
      final credential = session.credential;
      final cubit = SettingsCubit(
        AuthRepositoryImpl(ApiAuthDataSource(api, session)),
      );
      addTearDown(cubit.close);

      final update = cubit.changePassword(
        current: 'old-password',
        next: 'new-password',
        confirm: 'new-password',
      );
      expect(cubit.state.changingPassword, isTrue);
      expect(await update, isNull);
      expect(cubit.state.changingPassword, isFalse);
      expect(cubit.state.changed, 1);
      expect(session.credential, same(credential));
      expect(adapter.paths, [
        '/me',
        '/account/password',
        '/me',
        '/account/password',
      ]);
    },
  );

  test(
    'server incorrect_password is shown on the current password field',
    () async {
      final adapter = FakeHttpAdapter(
        (request) => request.path == '/me'
            ? jsonResponse(200, {'updatedAt': 'account-v1'})
            : jsonResponse(422, {'message': 'incorrect_password'}),
      );
      final (api, session) = await signedInApi(adapter);
      final cubit = SettingsCubit(
        AuthRepositoryImpl(ApiAuthDataSource(api, session)),
      );
      addTearDown(cubit.close);

      final failure = await cubit.changePassword(
        current: 'wrong-password',
        next: 'new-password',
        confirm: 'new-password',
      );
      expect(failure, isA<ValidationFailure>());
      expect(cubit.state.gaps, {SettingsField.current: SettingsGap.wrong});
      expect(adapter.paths, ['/me', '/account/password']);
    },
  );

  test(
    'email update sends the account revision and maps wrong passwords',
    () async {
      var attempts = 0;
      final adapter = FakeHttpAdapter((request) {
        if (request.path == '/me') {
          return jsonResponse(200, {'updatedAt': 'account-v1'});
        }
        expect(request.method, 'PUT');
        expect(request.path, '/account/email');
        expect(request.data, {
          'email': 'new@example.test',
          'currentPassword': 'old-password',
          'updatedAt': 'account-v1',
        });
        if (++attempts == 1) {
          return jsonResponse(422, {'message': 'incorrect_password'});
        }
        return jsonResponse(200, {
          'email': 'new@example.test',
          'status': 'approved',
          'name': {'ar': 'Clinic', 'en': 'Clinic'},
          'updatedAt': 'account-v2',
        });
      });
      final (api, session) = await signedInApi(adapter);
      final cubit = SettingsCubit(
        AuthRepositoryImpl(ApiAuthDataSource(api, session)),
      );
      addTearDown(cubit.close);

      final result = await cubit.changeEmail(
        email: 'new@example.test',
        current: 'old-password',
      );
      expect(result, isA<Err<ClinicAccount>>());
      expect(cubit.state.emailGaps, {SettingsField.current: SettingsGap.wrong});
      expect(cubit.state.changingEmail, isFalse);

      final update = await cubit.changeEmail(
        email: 'new@example.test',
        current: 'old-password',
      );
      expect((update as Ok<ClinicAccount>).value.email, 'new@example.test');
      expect(cubit.state.updatedAccount?.email, 'new@example.test');
      expect(cubit.state.emailGaps, isEmpty);
    },
  );

  group('password', () {
    late FakeAuthDataSource source;
    late SettingsCubit cubit;

    /// The mock clinic's own password, read from its file.
    late String current;

    setUp(() async {
      source = FakeAuthDataSource(
        bundle: DiskAssetBundle(),
        latency: Duration.zero,
      );
      final repository = AuthRepositoryImpl(source);
      cubit = SettingsCubit(repository);
      // The first account in the mock is the approved clinic.
      final accounts = await DiskAssetBundle().loadString(
        FakeAuthDataSource.asset,
      );
      final first = RegExp(
        r'"email": "([^"]+)"[\s\S]*?"password": "([^"]+)"',
      ).firstMatch(accounts)!;
      await repository.signIn(
        email: first.group(1)!,
        password: first.group(2)!,
      );
      current = first.group(2)!;
    });
    tearDown(() => cubit.close());

    test('an empty form is refused without asking the server', () async {
      final failure = await cubit.changePassword(
        current: '',
        next: '',
        confirm: '',
      );
      expect(failure, isA<ValidationFailure>());
      expect(cubit.state.gaps.keys, [
        SettingsField.current,
        SettingsField.next,
        SettingsField.confirm,
      ]);
    });

    test('a wrong current password marks that field only', () async {
      final failure = await cubit.changePassword(
        current: '$current-x',
        next: 'new-pass-1',
        confirm: 'new-pass-1',
      );
      expect(failure, isA<ValidationFailure>());
      expect(cubit.state.gaps, {SettingsField.current: SettingsGap.wrong});
      expect(cubit.state.changed, 0);
    });

    test('a changed password counts, and the old one stops working', () async {
      expect(
        await cubit.changePassword(
          current: current,
          next: 'new-pass-1',
          confirm: 'new-pass-1',
        ),
        isNull,
      );
      expect(cubit.state.changed, 1);
      expect(cubit.state.gaps, isEmpty);
      final again = await cubit.changePassword(
        current: current,
        next: 'new-pass-2',
        confirm: 'new-pass-2',
      );
      expect(again, isA<ValidationFailure>());
    });

    test('typing in a field takes its error away', () async {
      await cubit.changePassword(
        current: '',
        next: 'password',
        confirm: 'wrong-confirm',
      );
      cubit.edited(SettingsField.current);
      expect(cubit.state.gaps.keys, [SettingsField.confirm]);
    });
  });

  group('requests', () {
    late FakeBranchDataSource source;
    late BranchCubit cubit;

    setUp(() async {
      final store = FakeAppointmentDataSource(
        clock: FixedClock(),
        bundle: DiskAssetBundle(),
        latency: Duration.zero,
      );
      source = FakeBranchDataSource(
        bundle: DiskAssetBundle(),
        latency: Duration.zero,
        check: () => store,
        clock: FixedClock(),
      );
      cubit = BranchCubit(BranchRepositoryImpl(source));
      await cubit.load();
      cubit.select('hawalli');
    });
    tearDown(() => cubit.close());

    test('a freeze request keeps the day and can be taken back', () async {
      expect(await cubit.requestFreeze(), isNull);
      final b = cubit.state.selected!;
      expect(b.freeze, FreezeRequest.pending);
      expect(b.freezeRequestedOn, DateTime(2026, 12, 6));
      expect(b.lifecycle, BranchLifecycle.published);
      // The bar's own track is untouched: the branch works as usual.
      expect(b.request, BranchRequest.none);
      expect(await cubit.cancelFreeze(), isNull);
      expect(cubit.state.selected!.freeze, FreezeRequest.none);
      expect(cubit.state.selected!.freezeRequestedOn, isNull);
    });

    test('the same request twice is refused, others stay open (R52)', () async {
      await cubit.requestFreeze();
      expect(await cubit.requestFreeze(), isNotNull);
      // A delete is another request and goes through beside the freeze.
      expect(await cubit.requestDelete(), isNull);
      expect(await cubit.requestDelete(), isNotNull);
      final b = cubit.state.selected!;
      expect(b.freeze, FreezeRequest.pending);
      expect(b.request, BranchRequest.deletePending);
    });

    test('only a published branch can be frozen', () async {
      cubit.select('salmiya');
      expect(await cubit.requestFreeze(), isNotNull);
    });

    test('a refused freeze can be sent again', () async {
      await source.answer(
        'hawalli',
        freeze: FreezeRequest.rejected,
        freezeRequestedOn: DateTime(2026, 11, 1),
      );
      await cubit.load();
      expect(cubit.state.selected!.freeze, FreezeRequest.rejected);
      expect(await cubit.requestFreeze(), isNull);
      expect(cubit.state.selected!.freeze, FreezeRequest.pending);
      expect(cubit.state.selected!.freezeRequestedOn, DateTime(2026, 12, 6));
    });

    test('a delete request, then the admin approves it', () async {
      expect(await cubit.requestDelete(), isNull);
      expect(cubit.state.selected!.request, BranchRequest.deletePending);
      await source.answer(
        'hawalli',
        request: BranchRequest.deleteApproved,
        approval: DeleteApproval(
          remaining: 3,
          last: DateTime(2026, 12, 10, 16, 30),
        ),
      );
      await cubit.load();
      final b = cubit.state.selected!;
      expect(b.approval!.remaining, 3);
      expect(b.requestedOn, isNull);
      expect(await cubit.cancelDelete(), isNull);
      expect(cubit.state.selected!.approval, isNull);
    });

    test('renaming the clinic changes the name every header reads', () async {
      expect(
        await cubit.renameClinic(
          const LocalizedName(ar: 'مجمع النور', en: 'Alnoor Medical'),
        ),
        isNull,
      );
      expect(cubit.state.clinicName!.en, 'Alnoor Medical');
      await cubit.load();
      expect(cubit.state.clinicName!.ar, 'مجمع النور');
    });

    test(
      'a new branch is a draft, chosen at once, before the deleted',
      () async {
        final result = await cubit.createBranch(
          const BranchProfile(
            name: LocalizedName(ar: 'صباح السالم', en: 'Sabah Al-Salem'),
          ),
        );
        final created = (result as Ok<Branch>).value;
        expect(created.lifecycle, BranchLifecycle.draft);
        expect(cubit.state.selectedId, created.id);
        expect(cubit.state.branches.last.isDeleted, isTrue);
        expect(
          cubit.state.branches.where((b) => b.id == created.id),
          hasLength(1),
        );
      },
    );

    test('a branch goes for review once the check passes', () async {
      cubit.select('ahmadi');
      // The mock store has nothing for it: no speciality, no data.
      expect(await cubit.sendForReview(), isA<ValidationFailure>());
      expect(cubit.state.selected!.lifecycle, BranchLifecycle.draft);
    });
  });
}
