import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/patient_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/patient.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/patient_repository.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/cubit/patients_cubit.dart';

import '../../helpers/disk_asset_bundle.dart';
import '../../helpers/shell_fakes.dart';

class _MockPatients extends Mock implements PatientRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PatientsCubit cubit;

  setUp(() async {
    cubit = PatientsCubit(
      PatientRepositoryImpl(
        FakeAppointmentDataSource(
          clock: FixedClock(),
          bundle: DiskAssetBundle(),
          latency: Duration.zero,
        ),
      ),
    );
    await cubit.load('hawalli');
  });
  tearDown(() => cubit.close());

  test('lists everyone who booked in the app, sorted by name', () {
    final names = cubit.state.patients.map((p) => p.name).toList();
    expect(cubit.state.status, LoadStatus.ready);
    expect(names, hasLength(21));
    expect(names, orderedEquals([...names]..sort()));
    // The caller who booked by phone is not a patient of the app (R58).
    expect(names, isNot(contains('جاسم البلوشي')));
  });

  test('one row per person, counting every booking', () {
    final maryam = cubit.state.patients.firstWhere(
      (p) => p.name == 'مريم الصباح',
    );
    expect(maryam.bookings, 2);
    expect(maryam.lastAt, DateTime(2026, 12, 7, 19));
    expect(maryam.gender, Gender.female);
  });

  test('a dependant carries the account holder and their number', () {
    final noura = cubit.state.patients.firstWhere(
      (p) => p.name == 'نورة العجمي',
    );
    expect(noura.isDependant, isTrue);
    expect(noura.holderName, 'سالم العجمي');
    expect(noura.phone, hasLength(8));
  });

  test('searches by part of the name', () {
    cubit.search('الفضلي');
    expect(cubit.state.shown.map((p) => p.name), [
      'بدر الفضلي',
      'يعقوب الفضلي',
      'يوسف الفضلي',
    ]);
  });

  test('searches by the number, in either digit set', () {
    cubit.search('50002574');
    expect(cubit.state.shown.map((p) => p.name), ['مريم الصباح']);
    cubit.search('٥٠٠٠٢٥٧٤');
    expect(cubit.state.shown.map((p) => p.name), ['مريم الصباح']);
    cubit.search('5000 2574');
    expect(cubit.state.shown, hasLength(1));
  });

  test('a search with no match says so, and clearing brings the list back', () {
    cubit.search('زززز');
    expect(cubit.state.hasNoMatch, isTrue);
    expect(cubit.state.hasNoPatients, isFalse);
    cubit.search('');
    expect(cubit.state.shown, hasLength(21));
  });

  test('a branch nobody booked at has no patients', () async {
    await cubit.load('salmiya');
    expect(cubit.state.status, LoadStatus.ready);
    expect(cubit.state.hasNoPatients, isTrue);
    expect(cubit.state.hasNoMatch, isFalse);
  });

  test('another branch starts with an empty search', () async {
    cubit.search('مريم');
    await cubit.load('jahra');
    expect(cubit.state.query, isEmpty);
  });

  test('retrying the same branch keeps the search', () async {
    cubit.search('مريم');
    await cubit.retry();
    expect(cubit.state.query, 'مريم');
    expect(cubit.state.shown, hasLength(1));
  });

  test('no branch empties it; reset too', () async {
    await cubit.load(null);
    expect(cubit.state.patients, isEmpty);
    await cubit.load('hawalli');
    cubit.reset();
    expect(cubit.state.branchId, isNull);
  });

  group('a failing load', () {
    late _MockPatients repository;
    late PatientsCubit failing;

    setUp(() {
      repository = _MockPatients();
      failing = PatientsCubit(repository);
    });
    tearDown(() => failing.close());

    test('shows the failure, and retry recovers', () async {
      when(
        () => repository.patients('hawalli', refresh: false),
      ).thenAnswer((_) async => const Err(NetworkFailure()));
      await failing.load('hawalli');
      expect(failing.state.status, LoadStatus.failure);
      expect(failing.state.failure, const NetworkFailure());

      when(
        () => repository.patients('hawalli', refresh: true),
      ).thenAnswer((_) async => const Ok([]));
      await failing.retry();
      expect(failing.state.status, LoadStatus.ready);
      expect(failing.state.failure, isNull);
    });

    test('a silent refresh that fails keeps the list', () async {
      when(
        () => repository.patients('hawalli', refresh: false),
      ).thenAnswer((_) async => const Ok([]));
      await failing.load('hawalli');
      when(
        () => repository.patients('hawalli', refresh: false),
      ).thenAnswer((_) async => const Err(NetworkFailure()));
      await failing.refresh();
      expect(failing.state.status, LoadStatus.ready);
    });

    test('an old response is ignored after switching away and back', () async {
      final old = Completer<Result<List<Patient>>>();
      when(() => repository.patients('hawalli')).thenAnswer((_) => old.future);
      final firstLoad = failing.load('hawalli');
      when(
        () => repository.patients('jahra'),
      ).thenAnswer((_) async => const Ok([]));
      await failing.load('jahra');
      when(
        () => repository.patients('hawalli'),
      ).thenAnswer((_) async => Ok(cubit.state.patients));
      await failing.load('hawalli');
      old.complete(const Err(NetworkFailure()));
      await firstLoad;
      expect(failing.state.status, LoadStatus.ready);
      expect(failing.state.patients, cubit.state.patients);
    });
  });
}
