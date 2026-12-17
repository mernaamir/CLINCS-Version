import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/appointment_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/schedule_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/schedule_repository.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/cubit/schedule_cubit.dart';

import '../../helpers/disk_asset_bundle.dart';
import '../../helpers/shell_fakes.dart';

class _MockSchedule extends Mock implements ScheduleRepository {}

class _MockAppointments extends Mock implements AppointmentRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final clock = FixedClock();
  final today = DateTime(2026, 12, 6);
  late ScheduleCubit cubit;

  DateTime at(int hour, [int minute = 0]) =>
      DateTime(2026, 12, 6, hour, minute);

  Slot slotAt(DateTime time) =>
      cubit.state.day!.slots.firstWhere((s) => s.at == time);

  PhoneBookingRequest request(DateTime time) => PhoneBookingRequest(
    branchId: 'hawalli',
    doctorId: 'd-fahad',
    at: time,
    speciality: const Speciality(
      id: 'orthodontics',
      name: LocalizedName(ar: 'تقويم الأسنان', en: 'Orthodontics'),
    ),
    patientName: 'Maryam Alkandari',
    birthDate: DateTime(1990, 4, 12),
    phone: '50001234',
    civilId: '012345678901',
  );

  setUp(() async {
    final source = FakeAppointmentDataSource(
      clock: clock,
      bundle: DiskAssetBundle(),
      latency: Duration.zero,
    );
    cubit = ScheduleCubit(
      ScheduleRepositoryImpl(source),
      AppointmentRepositoryImpl(source),
      clock,
    );
    await cubit.load('hawalli');
  });
  tearDown(() => cubit.close());

  test('loads the first doctor, a 14-day strip and today', () {
    final s = cubit.state;
    expect(s.status, LoadStatus.ready);
    expect(s.doctors.map((d) => d.id), ['d-fahad', 'd-sara', 'd-noura']);
    expect(s.doctorId, 'd-fahad');
    expect(s.strip, hasLength(ScheduleCubit.stripDays));
    expect(s.strip.first.date, today);
    expect(s.date, today);
    expect(s.day!.slots, hasLength(11));
    expect(s.day!.freeCount, 7);
  });

  test('starts are sorted and keep their kinds (R68)', () {
    final slots = cubit.state.day!.slots;
    final times = slots.map((s) => s.at).toList();
    expect([...times]..sort(), times);
    expect(slotAt(at(11)).kind, SlotKind.app);
    expect(slotAt(at(17, 30)).kind, SlotKind.closed);
    expect(slotAt(at(19)).kind, SlotKind.free);
  });

  test('a full day, an off day and a leave day', () async {
    expect(cubit.state.strip[2].freeCount, 0);
    expect(cubit.state.strip[2].slots, isNotEmpty);
    // Friday: Fahad does not work.
    expect(cubit.state.strip[5].kind, DayKind.off);
    expect(cubit.state.strip[5].slots, isEmpty);

    await cubit.selectDoctor('d-noura');
    expect(cubit.state.doctorId, 'd-noura');
    expect(cubit.state.strip[3].kind, DayKind.leave);
    expect(cubit.state.strip[3].slots, isEmpty);
  });

  test('a date past the strip is loaded on its own (R66)', () async {
    final later = today.add(const Duration(days: 30));
    await cubit.selectDate(later);
    expect(cubit.state.status, LoadStatus.ready);
    expect(cubit.state.picked!.date, later);
    expect(cubit.state.day!.date, later);

    await cubit.selectDate(today.add(const Duration(days: 1)));
    expect(cubit.state.day!.date, today.add(const Duration(days: 1)));
  });

  test('booking a caller turns the start into a phone booking', () async {
    final failure = await cubit.bookPhone(request(at(19)));
    expect(failure, isNull);
    expect(slotAt(at(19)).kind, SlotKind.phone);
    expect(slotAt(at(19)).appointment!.patientName, 'Maryam Alkandari');
    expect(cubit.state.day!.freeCount, 6);
    expect(cubit.state.revision, 1);
    expect(cubit.state.busy, isFalse);

    expect(await cubit.bookPhone(request(at(19))), isA<ConflictFailure>());
  });

  test(
    'a start taken elsewhere first returns a conflict and shows it',
    () async {
      expect(slotAt(at(18, 30)).kind, SlotKind.free);
      final failure = await cubit.bookPhone(request(at(18, 30)));
      expect(failure, isA<ConflictFailure>());
      expect(slotAt(at(18, 30)).kind, isNot(SlotKind.free));
      expect(cubit.state.revision, 1);
    },
  );

  test('close a start, then open it again (R70)', () async {
    expect(await cubit.closeSlot(at(20)), isNull);
    expect(slotAt(at(20)).kind, SlotKind.closed);
    expect(await cubit.openClosedSlot(at(20)), isNull);
    expect(slotAt(at(20)).kind, SlotKind.free);
    expect(cubit.state.revision, 2);

    expect(await cubit.openClosedSlot(at(20)), isA<NotFoundFailure>());
    expect(cubit.state.revision, 2);
  });

  test('opening a phone booking frees its start', () async {
    await cubit.bookPhone(request(at(19)));
    final id = slotAt(at(19)).appointment!.id;
    expect(await cubit.openPhoneSlot(id), isNull);
    expect(slotAt(at(19)).kind, SlotKind.free);
  });

  test('another branch has its own doctors; null clears', () async {
    await cubit.load('jahra');
    expect(cubit.state.doctors.map((d) => d.id), ['d-ali']);
    expect(cubit.state.doctorId, 'd-ali');
    await cubit.load(null);
    expect(cubit.state.branchId, isNull);
    expect(cubit.state.doctors, isEmpty);
  });

  group('failures', () {
    late _MockSchedule schedule;
    late ScheduleCubit failing;

    setUp(() {
      schedule = _MockSchedule();
      failing = ScheduleCubit(schedule, _MockAppointments(), clock);
    });
    tearDown(() => failing.close());

    test('doctors fail, then retry succeeds', () async {
      when(
        () => schedule.doctors('hawalli'),
      ).thenAnswer((_) async => const Err(NetworkFailure()));
      await failing.load('hawalli');
      expect(failing.state.status, LoadStatus.failure);
      expect(failing.state.failure, const NetworkFailure());

      when(
        () => schedule.doctors('hawalli'),
      ).thenAnswer((_) async => const Ok(<Doctor>[]));
      await failing.retry();
      expect(failing.state.status, LoadStatus.ready);
      expect(failing.state.doctorId, isNull);
    });

    test('a failed silent refresh keeps the day on screen', () async {
      const doctor = Doctor(
        id: 'd-1',
        name: LocalizedName(ar: 'فهد', en: 'Fahad'),
        specialities: [],
      );
      final day = DoctorDay(date: today, kind: DayKind.working);
      when(
        () => schedule.doctors('hawalli'),
      ).thenAnswer((_) async => const Ok([doctor]));
      when(
        () => schedule.days('hawalli', 'd-1', today, ScheduleCubit.stripDays),
      ).thenAnswer((_) async => Ok([day]));
      await failing.load('hawalli');
      expect(failing.state.day, day);

      when(
        () => schedule.days('hawalli', 'd-1', today, ScheduleCubit.stripDays),
      ).thenAnswer((_) async => const Err(NetworkFailure()));
      await failing.refresh();
      expect(failing.state.status, LoadStatus.ready);
      expect(failing.state.day, day);
    });

    test('a late calendar response keeps the more recent date', () async {
      const doctor = Doctor(
        id: 'd-1',
        name: LocalizedName(ar: 'فهد', en: 'Fahad'),
        specialities: [],
      );
      final initial = DoctorDay(date: today, kind: DayKind.off);
      when(
        () => schedule.doctors('hawalli'),
      ).thenAnswer((_) async => const Ok([doctor]));
      when(
        () => schedule.days('hawalli', 'd-1', today, ScheduleCubit.stripDays),
      ).thenAnswer((_) async => Ok([initial]));
      await failing.load('hawalli');

      final later = DateTime(2026, 12, 27);
      final pending = Completer<Result<List<DoctorDay>>>();
      when(
        () => schedule.days('hawalli', 'd-1', later, 1),
      ).thenAnswer((_) => pending.future);
      final selecting = failing.selectDate(later);
      expect(failing.state.status, LoadStatus.loading);
      await failing.selectDate(today);
      pending.complete(Ok([DoctorDay(date: later, kind: DayKind.working)]));
      await selecting;
      expect(failing.state.status, LoadStatus.ready);
      expect(failing.state.day, initial);
    });

    test(
      'a silent strip refresh keeps the cached date selected meanwhile',
      () async {
        const doctor = Doctor(
          id: 'd-1',
          name: LocalizedName(ar: 'فهد', en: 'Fahad'),
          specialities: [],
        );
        final initial = DoctorDay(date: today, kind: DayKind.off);
        final later = DateTime(2026, 12, 27);
        final picked = DoctorDay(date: later, kind: DayKind.working);
        when(
          () => schedule.doctors('hawalli'),
        ).thenAnswer((_) async => const Ok([doctor]));
        when(
          () => schedule.days('hawalli', 'd-1', today, ScheduleCubit.stripDays),
        ).thenAnswer((_) async => Ok([initial]));
        when(
          () => schedule.days('hawalli', 'd-1', later, 1),
        ).thenAnswer((_) async => Ok([picked]));
        await failing.load('hawalli');
        await failing.selectDate(later);
        await failing.selectDate(today);

        final pending = Completer<Result<List<DoctorDay>>>();
        when(
          () => schedule.days('hawalli', 'd-1', today, ScheduleCubit.stripDays),
        ).thenAnswer((_) => pending.future);
        final refreshing = failing.refresh();
        await failing.selectDate(later);
        final updated = DoctorDay(date: today, kind: DayKind.working);
        pending.complete(Ok([updated]));
        await refreshing;

        expect(failing.state.day, picked);
        expect(failing.state.strip, [updated]);
      },
    );
  });
}
