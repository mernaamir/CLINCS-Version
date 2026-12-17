import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/catalogue_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/profile_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/branches/data/repositories/branch_repository_impl.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_branch_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_catalogue_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_profile_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/shell_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BranchCubit branches;
  late ProfileCubit profile;
  late WorkspaceRemoteDataSource workspace;
  late FakeHttpAdapter adapter;
  Map<String, Object?>? created;
  final calls = <(String, String)>[];
  final details = <Object?>[];
  final insurance = <Object?>[];
  var failReload = false;
  var failInsurance = false;

  setUp(() async {
    created = null;
    calls.clear();
    details.clear();
    insurance.clear();
    failReload = false;
    failInsurance = false;
    adapter = FakeHttpAdapter((request) {
      calls.add((request.method, request.path));
      switch (request.path) {
        case '/bootstrap':
          if (created != null && failReload) {
            failReload = false;
            return jsonResponse(503, {});
          }
          return jsonResponse(200, {
            'account': {'name': _name, 'updatedAt': 'account-v1'},
            'branches': [
              if (created case final saved?)
                {
                  'id': 42,
                  'state': 'active',
                  'published': false,
                  'hasUnpublishedChanges': false,
                  'updatedAt': 'branch-v1',
                  'profile': saved,
                },
            ],
            'appointments': <Object?>[],
          });
        case '/branches':
          details.add(request.data);
          final body = request.data as Map<String, Object?>;
          created = body['profile']! as Map<String, Object?>;
          return jsonResponse(200, {'id': 42});
        case '/branches/42/insurance':
          insurance.add(request.data);
          if (failInsurance) {
            failInsurance = false;
            return jsonResponse(503, {});
          }
          return jsonResponse(200, {'updatedAt': 'branch-v2'});
        default:
          throw StateError('Unexpected ${request.method} ${request.path}');
      }
    });
    final (api, session) = await signedInApi(adapter);
    workspace = WorkspaceRemoteDataSource(api, session);
    final writer = BranchWriter(api, workspace);
    final clock = FixedClock();
    branches = BranchCubit(
      BranchRepositoryImpl(ApiBranchDataSource(api, workspace, writer, clock)),
    );
    profile = ProfileCubit(
      ProfileRepositoryImpl(ApiProfileDataSource(workspace, writer)),
      CatalogueRepositoryImpl(ApiCatalogueDataSource(workspace, writer, clock)),
    );
    addTearDown(profile.close);
    addTearDown(branches.close);
    await branches.load();
    await profile.startNew();
    calls.clear();
    profile
      ..setText(ProfileField.nameAr, 'عيادة الفرع ')
      ..setText(ProfileField.nameEn, ' New Branch ')
      ..setText(ProfileField.addressAr, 'عنوان')
      ..setText(ProfileField.addressEn, 'Street')
      ..setText(ProfileField.phone, '22001100')
      ..setText(ProfileField.mapsUrl, 'https://maps.google.com/?q=Clinic')
      ..setGovernorate('3')
      ..setArea('30');
  });

  test(
    'posts the full profile, reloads the new branch and then saves insurance',
    () async {
      profile
        ..toggleInsurer('8')
        ..toggleInsurer('7');
      expect(await profile.save(create: branches.createBranch), isNull);

      expect(calls, [
        ('POST', '/branches'),
        ('GET', '/bootstrap'),
        ('PUT', '/branches/42/insurance'),
      ]);
      expect(details.single, {
        'profile': {
          'name': {'ar': 'عيادة الفرع', 'en': 'New Branch'},
          'address': {'ar': 'عنوان', 'en': 'Street'},
          'governorateId': 3,
          'areaId': 30,
          'phone': '22001100',
          'mapsUrl': 'https://maps.google.com/?q=Clinic',
          'hours': List.filled(7, <Object?>[]),
          'departments': <Object?>[],
        },
      });
      expect(insurance.single, {
        'ids': [7, 8],
        'updatedAt': 'branch-v1',
      });
      expect(branches.state.selectedId, '42');
      expect(branches.state.selected!.lifecycle, BranchLifecycle.draft);
      expect(profile.state.saved.insurerIds, {'7', '8'});
      expect(profile.state.saved.name.en, 'New Branch');
      expect((await workspace.branch('42')).version, 'branch-v2');
    },
  );

  test(
    'an unchanged draft without insurers needs only create and reload',
    () async {
      expect(await profile.save(create: branches.createBranch), isNull);
      expect(await profile.save(create: branches.createBranch), isNull);
      expect(calls, [('POST', '/branches'), ('GET', '/bootstrap')]);
      expect(profile.state.saved.mapsResolved, isTrue);
      expect(insurance, isEmpty);
    },
  );

  test(
    'retries bootstrap and insurance failures on the already created draft',
    () async {
      profile.toggleInsurer('7');
      failReload = true;
      failInsurance = true;
      expect(
        await profile.save(create: branches.createBranch),
        isA<ServerFailure>(),
      );
      expect(profile.state.branchId, isNull);
      expect(branches.state.selectedId, isNull);
      expect(
        await profile.save(create: branches.createBranch),
        isA<ServerFailure>(),
      );
      expect(profile.state.branchId, '42');
      expect(profile.state.saved.insurerIds, isEmpty);
      expect(await profile.save(create: branches.createBranch), isNull);

      expect(calls, [
        ('POST', '/branches'),
        ('GET', '/bootstrap'),
        ('GET', '/bootstrap'),
        ('PUT', '/branches/42/insurance'),
        ('PUT', '/branches/42/insurance'),
      ]);
      expect(profile.state.saved.insurerIds, {'7'});
      expect(branches.state.branches.map((branch) => branch.id), ['42']);
    },
  );
}

const _name = {'ar': 'عيادة', 'en': 'Clinic'};
