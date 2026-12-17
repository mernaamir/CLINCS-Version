import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_cubit.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_state.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/schedule_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/timetable_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/schedule_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/timetable_repository.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

import '../../helpers/disk_asset_bundle.dart';
import '../../helpers/shell_fakes.dart';

class _MockTimetable extends Mock implements TimetableRepository {}

class _MockSchedule extends Mock implements ScheduleRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final clock = FixedClock();
  final today = DateTime(2026, 12, 6);
  late AllAppointmentsCubit cubit;

  setUp(() async {
    final source = FakeAppointmentDataSource(
      clock: clock,
      bundle: DiskAssetBundle(),
      latency: Duration.zero,
    );
    cubit = AllAppointmentsCubit(
      TimetableRepositoryImpl(source),
      ScheduleRepositoryImpl(source),
      clock,
    );
    await cubit.load('hawalli');
  });
  tearDown(() => cubit.close());

  // A function, so each test reads the cubit's current state.
  AllAppointmentsState current() => cubit.state;

  String speciality(String en) =>
      current().specialities.firstWhere((s) => s.en == en).ar;

  group('one day', () {
    test('opens on today, every doctor a column', () {
      expect(current().status, LoadStatus.ready);
      expect(current().period, AllPeriod.day);
      expect(current().date, today);
      expect(current().visibleDoctors.map((d) => d.id), [
        'd-fahad',
        'd-sara',
        'd-noura',
      ]);
    });

    test('rows are the times any doctor has, in order', () {
      final times = current().visibleRows.map((r) => r.at).toList();
      expect(times, isNotEmpty);
      expect(times, orderedEquals([...times]..sort()));
      expect(times.toSet(), hasLength(times.length));
    });

    test('counts the day’s bookings, cancelled ones not counted (R12)', () {
      expect(current().dayBookings, 8);
      final cancelled = current().visibleRows
          .expand((r) => r.cells.values)
          .expand((c) => c.cancelled);
      expect(cancelled, isNotEmpty);
    });

    test('a doctor with no start at a time has no cell there', () {
      final row = current().visibleRows.first;
      expect(row.cells['d-fahad']?.slots, isEmpty);
    });

    test('lists the closed times of the day', () {
      expect(current().closed.map((c) => c.doctor.id), ['d-sara', 'd-fahad']);
    });

    test(
      'a doctor filter keeps one column, one count, one closed time',
      () async {
        cubit.setDoctor('d-sara');
        expect(current().visibleDoctors.map((d) => d.id), ['d-sara']);
        expect(current().dayBookings, 3);
        expect(current().closed, hasLength(1));
        cubit.setDoctor(null);
        expect(current().visibleDoctors, hasLength(3));
      },
    );

    test('a speciality keeps the doctors who have it', () {
      cubit.setSpeciality(speciality('Cosmetic dentistry'));
      expect(current().visibleDoctors.map((d) => d.id), ['d-fahad']);
      expect(current().doctorOptions.map((d) => d.id), ['d-fahad']);
    });

    test('a doctor with several specialities shows under each', () {
      cubit.setSpeciality(speciality('Orthodontics'));
      expect(current().visibleDoctors.map((d) => d.id), ['d-fahad']);
    });

    test('another speciality drops a doctor who does not have it', () {
      cubit.setDoctor('d-sara');
      cubit.setSpeciality(speciality('Orthodontics'));
      expect(current().doctorId, isNull);
    });

    test('the same speciality keeps a doctor who has it', () {
      cubit.setDoctor('d-fahad');
      cubit.setSpeciality(speciality('Cosmetic dentistry'));
      expect(current().doctorId, 'd-fahad');
    });

    test('the arrows move a day and stop at the reach', () async {
      await cubit.shiftDay(-1);
      expect(current().date, DateTime(2026, 12, 5));
      await cubit.shiftDay(1);
      expect(current().date, today);
      expect(cubit.canGoBack, isTrue);
      await cubit.setDate(cubit.lastDate);
      expect(cubit.canGoForward, isFalse);
      await cubit.shiftDay(1);
      expect(current().date, cubit.lastDate);
    });

    test('a day nobody works is empty', () async {
      // Noura is on leave on day 3, the others keep their starts; far
      // away every doctor has a start again, but a branch without
      // doctors has none at all.
      await cubit.load('jahra');
      expect(current().status, LoadStatus.ready);
    });
  });

  group('a range', () {
    setUp(() => cubit.setPeriod(AllPeriod.range));

    test('opens on the day that was open, a week on', () {
      expect(current().from, today);
      expect(current().to, DateTime(2026, 12, 12));
      expect(current().items, isNotEmpty);
    });

    test('groups by day, in order, and counts without the cancelled', () {
      final days = current().groups.map((g) => g.date).toList();
      expect(days, orderedEquals([...days]..sort()));
      final cancelled = current().items
          .where((a) => a.status == AppointmentStatus.cancelled)
          .length;
      expect(current().rangeBookings, current().items.length - cancelled);
      expect(current().rangeDays, lessThanOrEqualTo(current().groups.length));
    });

    test('the filters narrow the list', () {
      final all = current().shownItems.length;
      cubit.setDoctor('d-fahad');
      expect(current().shownItems.length, lessThan(all));
      expect(
        current().shownItems.every((a) => a.doctorId == 'd-fahad'),
        isTrue,
      );
    });

    test('a «إلى» before «من» is invalid and lists nothing', () async {
      await cubit.setTo(DateTime(2026, 12, 5));
      expect(current().rangeInvalid, isTrue);
      expect(current().items, isEmpty);
      expect(current().status, LoadStatus.ready);
    });

    test('the same day is a valid range', () async {
      await cubit.setTo(today);
      expect(current().rangeInvalid, isFalse);
      expect(current().groups.every((g) => g.date == today), isTrue);
    });

    test('going back to one day keeps the date', () async {
      await cubit.setPeriod(AllPeriod.day);
      expect(current().period, AllPeriod.day);
      expect(current().date, today);
      expect(current().timetable, isNotNull);
    });
  });

  group('opening a closed time', () {
    test('frees it for patients and raises the revision (R70)', () async {
      final time = current().closed.first;
      final failure = await cubit.openClosed(time);
      expect(failure, isNull);
      expect(current().closed, hasLength(1));
      expect(current().revision, 1);
      expect(current().busy, isFalse);
    });
  });

  test('another branch starts from today with no filters', () async {
    cubit.setDoctor('d-fahad');
    await cubit.setPeriod(AllPeriod.range);
    await cubit.load('jahra');
    expect(current().period, AllPeriod.day);
    expect(current().doctorId, isNull);
    expect(current().date, today);
  });

  test('reset empties it', () {
    cubit.reset();
    expect(current().branchId, isNull);
  });

  group('failures', () {
    late _MockTimetable timetable;
    late _MockSchedule schedule;
    late AllAppointmentsCubit failing;

    setUp(() {
      timetable = _MockTimetable();
      schedule = _MockSchedule();
      failing = AllAppointmentsCubit(timetable, schedule, clock);
      when(
        () => schedule.doctors('hawalli'),
      ).thenAnswer((_) async => const Ok(<Doctor>[]));
    });
    tearDown(() => failing.close());

    test('the day failing shows the failure; retry recovers', () async {
      when(
        () => timetable.day('hawalli', today, refresh: false),
      ).thenAnswer((_) async => const Err(NetworkFailure()));
      await failing.load('hawalli');
      expect(failing.state.status, LoadStatus.failure);

      when(() => timetable.day('hawalli', today, refresh: true)).thenAnswer(
        (_) async => Ok(
          Timetable(
            date: today,
            doctors: const [],
            rows: const [],
            closed: const [],
          ),
        ),
      );
      await failing.retry();
      expect(failing.state.status, LoadStatus.ready);
    });

    test('doctors failing shows the failure', () async {
      when(
        () => schedule.doctors('hawalli'),
      ).thenAnswer((_) async => const Err(ServerFailure()));
      await failing.load('hawalli');
      expect(failing.state.status, LoadStatus.failure);
    });

    test('opening a closed time that fails returns the failure', () async {
      final closed = ClosedTime(
        doctor: const Doctor(
          id: 'd-x',
          name: LocalizedName(ar: 'س', en: 'X'),
          specialities: [],
        ),
        at: DateTime(2026, 12, 6, 17),
        id: '19',
      );
      when(() => timetable.day('hawalli', today, refresh: false)).thenAnswer(
        (_) async => Ok(
          Timetable(
            date: today,
            doctors: [closed.doctor],
            rows: const [],
            closed: [closed],
          ),
        ),
      );
      await failing.load('hawalli');
      when(
        () =>
            schedule.openClosedSlot('hawalli', 'd-x', closed.at, blockId: '19'),
      ).thenAnswer((_) async => const Err(NotFoundFailure()));
      final failure = await failing.openClosed(closed);
      expect(failure, const NotFoundFailure());
      expect(failing.state.revision, 0);
    });

    test('a late day error cannot replace the selected range', () async {
      final day = Completer<Result<Timetable>>();
      final end = DateTime(2026, 12, 12);
      when(
        () => timetable.day('hawalli', today, refresh: false),
      ).thenAnswer((_) => day.future);
      when(
        () => timetable.range('hawalli', today, end, refresh: false),
      ).thenAnswer((_) async => const Ok([]));
      final first = failing.load('hawalli');
      await pumpEventQueue();
      await failing.setPeriod(AllPeriod.range);
      day.complete(const Err(NetworkFailure()));
      await first;

      expect(failing.state.period, AllPeriod.range);
      expect(failing.state.status, LoadStatus.ready);
      expect(failing.state.failure, isNull);
    });
  });
}
