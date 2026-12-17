import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/branches/data/datasources/fake_branch_data_source.dart';
import 'package:urclinic_clinic_app/features/branches/data/repositories/branch_repository_impl.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/domain/repositories/branch_repository.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';

import '../../helpers/disk_asset_bundle.dart';

class _StaleRepository extends Mock implements BranchRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BranchRepositoryImpl repository;
  setUp(
    () => repository = BranchRepositoryImpl(
      FakeBranchDataSource(bundle: DiskAssetBundle(), latency: Duration.zero),
    ),
  );

  group('mock branches', () {
    test('one branch per drawn state, names in both languages', () async {
      final result = await repository.load();
      final clinic = (result as Ok<ClinicBranches>).value;
      expect(clinic.clinicName.of('en'), 'Alnoor Dental Clinic');
      expect(clinic.branches.map((b) => b.lifecycle).toSet(), {
        ...BranchLifecycle.values,
      });
      final deleted = clinic.branches.singleWhere((b) => b.isDeleted);
      expect(deleted.restoreDaysLeft, isNotNull);
    });

    test('an unknown branch answers not found', () async {
      final result = await repository.publish('nowhere');
      expect(
        result,
        isA<Err<Branch>>().having(
          (e) => e.failure,
          'f',
          isA<NotFoundFailure>(),
        ),
      );
    });
  });

  group('BranchCubit', () {
    late BranchCubit cubit;
    setUp(() async {
      cubit = BranchCubit(repository);
      await cubit.load();
    });
    tearDown(() => cubit.close());

    test('starts on the first branch, deleted branches last', () {
      expect(cubit.state.status, LoadStatus.ready);
      expect(cubit.state.selected!.id, 'hawalli');
      expect(cubit.state.branches.last.isDeleted, isTrue);
    });

    test('publish clears the saved changes', () async {
      expect(cubit.state.selected!.hasChanges, isTrue);
      expect(await cubit.publish(), isNull);
      expect(cubit.state.selected!.hasChanges, isFalse);
      expect(cubit.state.busy, isFalse);
    });

    test('the emergency switch is a draft until published (R57)', () async {
      expect(cubit.state.selected!.emergencyOn, isTrue);
      expect(cubit.state.selected!.emergencyLive, isTrue);

      expect(await cubit.setEmergency(on: false), isNull);
      var b = cubit.state.selected!;
      expect(b.emergencyOn, isFalse);
      expect(b.emergencyLive, isTrue);
      expect(b.emergencyPending, isTrue);
      expect(b.hasChanges, isTrue);

      expect(await cubit.publish(), isNull);
      b = cubit.state.selected!;
      expect(b.emergencyLive, isFalse);
      expect(b.emergencyPending, isFalse);
      expect(b.hasChanges, isFalse);
    });

    test('switching back leaves only the other edits to publish', () async {
      await cubit.publish();
      await cubit.setEmergency(on: false);
      expect(cubit.state.selected!.hasChanges, isTrue);
      await cubit.setEmergency(on: true);
      expect(cubit.state.selected!.emergencyPending, isFalse);
      expect(cubit.state.selected!.hasChanges, isFalse);
    });

    test('an approved branch is published', () async {
      cubit.select('mangaf');
      await cubit.publish();
      expect(cubit.state.selected!.lifecycle, BranchLifecycle.published);
    });

    test('unfreeze request, then cancel', () async {
      cubit.select('jahra');
      await cubit.requestUnfreeze();
      expect(cubit.state.selected!.request, BranchRequest.unfreezePending);
      await cubit.cancelUnfreeze();
      expect(cubit.state.selected!.request, BranchRequest.none);
      expect(cubit.state.selected!.lifecycle, BranchLifecycle.frozen);
    });

    test('restore request, then cancel', () async {
      cubit.select('farwaniya');
      await cubit.requestRestore();
      expect(cubit.state.selected!.request, BranchRequest.restorePending);
      await cubit.cancelRestore();
      expect(cubit.state.selected!.request, BranchRequest.none);
    });

    test('reload keeps the chosen branch', () async {
      cubit.select('salmiya');
      await cubit.load();
      expect(cubit.state.selectedId, 'salmiya');
    });

    test('a saved profile names the selected branch', () {
      const name = LocalizedName(ar: 'حولي ٢', en: 'Hawalli 2');
      cubit.markChanged(name: name);
      expect(cubit.state.selected!.name, name);
      expect(cubit.state.selected!.hasChanges, isTrue);
      cubit.markChanged();
      expect(cubit.state.selected!.name, name);
    });

    test('renaming the clinic leaves every open branch to publish', () async {
      const name = LocalizedName(ar: 'النور', en: 'Alnoor');
      expect(await cubit.renameClinic(name), isNull);
      expect(cubit.state.clinicName, name);
      for (final b in cubit.state.branches) {
        expect(b.hasChanges, !b.isDeleted, reason: b.id);
      }
    });
  });

  test('a stale request (409) reloads the branches', () async {
    final stale = _StaleRepository();
    final clinic = (await repository.load() as Ok<ClinicBranches>).value;
    when(stale.load).thenAnswer((_) async => Ok(clinic));
    when(
      () => stale.requestFreeze(any()),
    ).thenAnswer((_) async => const Err(ConflictFailure()));
    final cubit = BranchCubit(stale);
    await cubit.load();
    expect(await cubit.requestFreeze(), isA<ConflictFailure>());
    await pumpEventQueue();
    verify(stale.load).called(2);
    await cubit.close();
  });
}
