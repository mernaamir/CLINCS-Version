import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/catalogue_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/profile_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/branches/data/datasources/fake_branch_data_source.dart';
import 'package:urclinic_clinic_app/features/branches/data/repositories/branch_repository_impl.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/new_branch/domain/services/new_branch_steps.dart';
import 'package:urclinic_clinic_app/features/new_branch/presentation/cubit/new_branch_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';

import '../../helpers/disk_asset_bundle.dart';
import '../../helpers/shell_fakes.dart';

DoctorProfile _doctor({required bool times}) => DoctorProfile(
  id: 'd',
  name: const LocalizedName(ar: 'س', en: 'S'),
  gender: null,
  title: const LocalizedName(ar: '', en: ''),
  bio: const LocalizedName(ar: '', en: ''),
  week: [
    if (times) const WeekDay(working: true, starts: [960]) else const WeekDay(),
    ...emptyWeek.skip(1),
  ],
);

Speciality get _speciality => const Speciality(
  id: 's',
  name: LocalizedName(ar: 'تخصص', en: 'Speciality'),
);

/// «فرع جديد» (phase 10, R37): the steps and the first save that makes
/// the branch.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('steps', () {
    test('nothing opens before the data is saved', () {
      final steps = newBranchSteps(dataSaved: false);
      expect(steps.data, StepStatus.todo);
      expect(steps.doctors, StepStatus.locked);
      expect(steps.times, StepStatus.locked);
      expect(steps.ready, isFalse);
    });

    test('doctors open after the data, times after the doctors', () {
      var steps = newBranchSteps(dataSaved: true, catalogue: const Catalogue());
      expect(steps.data, StepStatus.done);
      expect(steps.doctors, StepStatus.todo);
      expect(steps.times, StepStatus.locked);

      // A speciality alone is not enough: the step wants a doctor too.
      steps = newBranchSteps(
        dataSaved: true,
        catalogue: Catalogue(specialities: [_speciality]),
      );
      expect(steps.doctors, StepStatus.todo);

      steps = newBranchSteps(
        dataSaved: true,
        catalogue: Catalogue(
          specialities: [_speciality],
          doctors: [_doctor(times: false)],
        ),
      );
      expect(steps.doctors, StepStatus.done);
      expect(steps.times, StepStatus.todo);
      expect((steps.specialities, steps.doctorCount), (1, 1));
    });

    test('ready once every doctor has a start', () {
      final steps = newBranchSteps(
        dataSaved: true,
        catalogue: Catalogue(
          specialities: [_speciality],
          doctors: [_doctor(times: true), _doctor(times: true)],
        ),
      );
      expect(steps.ready, isTrue);
      final one = newBranchSteps(
        dataSaved: true,
        catalogue: Catalogue(
          specialities: [_speciality],
          doctors: [_doctor(times: true), _doctor(times: false)],
        ),
      );
      expect(one.times, StepStatus.todo);
      expect(one.ready, isFalse);
    });
  });

  group('the first save', () {
    late FakeAppointmentDataSource store;
    late BranchCubit branches;
    late ProfileCubit profile;

    setUp(() async {
      store = FakeAppointmentDataSource(
        clock: FixedClock(),
        bundle: DiskAssetBundle(),
        latency: Duration.zero,
      );
      branches = BranchCubit(
        BranchRepositoryImpl(
          FakeBranchDataSource(
            bundle: DiskAssetBundle(),
            latency: Duration.zero,
            check: () => store,
            profiles: () => store,
            clock: FixedClock(),
          ),
        ),
      );
      await branches.load();
      profile = ProfileCubit(
        ProfileRepositoryImpl(store),
        CatalogueRepositoryImpl(store),
      );
    });
    tearDown(() async {
      await profile.close();
      await branches.close();
    });

    void fill() {
      profile
        ..setText(ProfileField.nameAr, 'صباح السالم')
        ..setText(ProfileField.nameEn, 'Sabah Al-Salem')
        ..setGovernorate('hawalli')
        ..setArea('salmiya')
        ..setText(ProfileField.addressAr, 'قطعة ٣، شارع ٥')
        ..setText(ProfileField.addressEn, 'Block 3, Street 5')
        ..setText(ProfileField.phone, '22001100')
        ..setText(
          ProfileField.mapsUrl,
          'https://maps.google.com/?q=Sabah+Al-Salem',
        );
    }

    test('starts empty with the admin\'s lists, and no branch', () async {
      await profile.startNew();
      expect(profile.state.status, LoadStatus.ready);
      expect(profile.state.branchId, isNull);
      expect(profile.state.form, const BranchProfile());
      expect(profile.state.data!.governorates, isNotEmpty);
    });

    test('a form that can\'t save makes no branch', () async {
      await profile.startNew();
      final before = branches.state.branches.length;
      final failure = await profile.save(create: branches.createBranch);
      expect(failure, isA<ValidationFailure>());
      expect(profile.state.showErrors, isTrue);
      expect(branches.state.branches, hasLength(before));
    });

    test('saving creates the draft, selects it and saves its data', () async {
      await profile.startNew();
      fill();
      expect(await profile.save(create: branches.createBranch), isNull);
      final id = profile.state.branchId!;
      expect(branches.state.selectedId, id);
      final branch = branches.state.selected!;
      expect(branch.lifecycle, BranchLifecycle.draft);
      expect(branch.name.ar, 'صباح السالم');
      expect(profile.state.saved.phone, '22001100');
      final again = await ProfileRepositoryImpl(store).profile(id);
      expect((again as Ok<ProfileData>).value.profile.mapsResolved, isTrue);
    });

    test('a rejected first save leaves the branch list unchanged', () async {
      await profile.startNew();
      fill();
      profile.setText(ProfileField.mapsUrl, 'https://maps.google.com/');
      final before = branches.state.branches.length;
      final failure = await profile.save(create: branches.createBranch);
      expect(failure, isA<ValidationFailure>());
      expect(branches.state.branches, hasLength(before));
      profile.setText(
        ProfileField.mapsUrl,
        'https://maps.google.com/?q=Sabah+Al-Salem',
      );
      expect(await profile.save(create: branches.createBranch), isNull);
      expect(branches.state.branches, hasLength(before + 1));
    });

    test('the steps follow the new branch\'s doctors', () async {
      await profile.startNew();
      fill();
      await profile.save(create: branches.createBranch);
      final steps = NewBranchCubit(CatalogueRepositoryImpl(store));
      addTearDown(steps.close);
      await steps.load(profile.state.branchId!);
      expect(steps.state.catalogue!.doctors, isEmpty);
      expect(
        newBranchSteps(
          dataSaved: true,
          catalogue: steps.state.catalogue,
        ).doctors,
        StepStatus.todo,
      );
    });
  });
}
