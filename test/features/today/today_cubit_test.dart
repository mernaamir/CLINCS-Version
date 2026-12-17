import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/appointment_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:urclinic_clinic_app/features/emergency/data/datasources/fake_emergency_data_source.dart';
import 'package:urclinic_clinic_app/features/emergency/data/repositories/emergency_repository_impl.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/entities/emergency_request.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

import '../../helpers/disk_asset_bundle.dart';
import '../../helpers/shell_fakes.dart';

class _FailingAttendance extends Mock implements AppointmentRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => registerFallbackValue(AppointmentStatus.confirmed));

  final clock = FixedClock();
  late AppointmentRepositoryImpl appointments;
  late EmergencyRepositoryImpl emergencies;
  late TodayCubit cubit;

  setUp(() async {
    appointments = AppointmentRepositoryImpl(
      FakeAppointmentDataSource(
        clock: clock,
        bundle: DiskAssetBundle(),
        latency: Duration.zero,
      ),
    );
    emergencies = EmergencyRepositoryImpl(
      FakeEmergencyDataSource(
        clock: clock,
        bundle: DiskAssetBundle(),
        latency: Duration.zero,
      ),
    );
    cubit = TodayCubit(appointments, emergencies, clock);
    await cubit.load('hawalli');
  });
  tearDown(() => cubit.close());

  final now = testNow;

  test('slots fall on the half hour, today only, by start time', () {
    final s = cubit.state;
    expect(s.status, LoadStatus.ready);
    for (final a in s.appointments) {
      expect(a.at.minute % 30, 0);
      expect(a.at.day, now.day);
    }
    final times = s.appointments.map((a) => a.at).toList();
    expect([...times]..sort(), times);
  });

  test('counters (R64): cancelled leave the list but are counted', () {
    final s = cubit.state;
    expect(s.cancelledCount, 1);
    expect(s.listed.any((a) => a.status == AppointmentStatus.cancelled), false);
    expect(s.bookedCount, s.appointments.length - 1);
    expect(s.closedSlots, 2);
    expect(s.newEmergencies, hasLength(2));
  });

  test('attendance waits for the start time; phone bookings have none', () {
    final due = cubit.state.needingAttendance(now);
    expect(due.map((a) => a.id), ['a-1031', 'a-1033']);
    expect(due.every((a) => a.hasStarted(now)), isTrue);
    final phone = cubit.state.listed.firstWhere((a) => a.isPhone);
    expect(phone.hasStarted(now), isTrue);
    expect(phone.needsAttendance(now), isFalse);
    expect(cubit.state.next(now)!.id, 'a-1040');
  });

  test('mark, then undo back to confirmed (R16)', () async {
    expect(
      await cubit.markAttendance('a-1031', AppointmentStatus.notAttended),
      isNull,
    );
    expect(cubit.state.needingAttendance(now), hasLength(1));
    expect(cubit.state.marked, {'a-1031': AppointmentStatus.confirmed});

    await cubit.undoAttendance('a-1031');
    final a = cubit.state.appointments.firstWhere((a) => a.id == 'a-1031');
    expect(a.status, AppointmentStatus.confirmed);
    expect(cubit.state.marked, isEmpty);
    expect(cubit.state.needingAttendance(now), hasLength(2));
  });

  test('a failed save puts the row back', () async {
    final failing = _FailingAttendance();
    when(
      () => failing.today(any()),
    ).thenAnswer((_) => appointments.today('hawalli'));
    when(
      () => failing.setAttendance(any(), any()),
    ).thenAnswer((_) async => const Err(NetworkFailure()));
    final c = TodayCubit(failing, emergencies, clock);
    await c.load('hawalli');
    final failure = await c.markAttendance(
      'a-1031',
      AppointmentStatus.attended,
    );
    expect(failure, isA<NetworkFailure>());
    expect(c.state.needingAttendance(now), hasLength(2));
    expect(c.state.marked, isEmpty);
    await c.close();
  });

  test('emergency arrived, then back to new', () async {
    await cubit.setEmergency('e-312', EmergencyStatus.arrived);
    expect(cubit.state.newEmergencies.map((r) => r.id), ['e-311']);
    await cubit.setEmergency('e-312', EmergencyStatus.newRequest);
    expect(cubit.state.newEmergencies, hasLength(2));
  });

  test('cancel moves it to "cancelled today" with its reason', () async {
    expect(await cubit.cancel('a-1040', 'الطبيب عنده ظرف طارئ'), isNull);
    final a = cubit.state.appointments.firstWhere((a) => a.id == 'a-1040');
    expect(a.status, AppointmentStatus.cancelled);
    expect(a.cancelReason, 'الطبيب عنده ظرف طارئ');
    expect(cubit.state.cancelledCount, 2);
  });

  test('opening a phone booking time removes it', () async {
    final before = cubit.state.bookedCount;
    expect(await cubit.openPhoneSlot('p-hawalli-1'), isNull);
    expect(cubit.state.bookedCount, before - 1);
  });

  test('a branch with nothing today is ready and empty', () async {
    await cubit.load('salmiya');
    expect(cubit.state.status, LoadStatus.ready);
    expect(cubit.state.appointments, isEmpty);
  });

  test('a stale change (409) reloads the day from the server', () async {
    final stale = _FailingAttendance();
    when(
      () => stale.today(any(), refresh: any(named: 'refresh')),
    ).thenAnswer((_) => appointments.today('hawalli'));
    when(
      () => stale.setAttendance(any(), any()),
    ).thenAnswer((_) async => const Err(ConflictFailure()));
    final c = TodayCubit(stale, emergencies, clock);
    await c.load('hawalli');
    final failure = await c.markAttendance(
      'a-1031',
      AppointmentStatus.attended,
    );
    await pumpEventQueue();
    expect(failure, isA<ConflictFailure>());
    verify(() => stale.today('hawalli', refresh: true)).called(1);
    await c.close();
  });

  test('a refresh that started before a change does not undo it', () async {
    final slow = _FailingAttendance();
    final day = switch (await appointments.today('hawalli')) {
      Ok(:final value) => value,
      Err() => fail('the fake day did not load'),
    };
    final answer = Completer<Result<DaySchedule>>();
    var calls = 0;
    when(
      () => slow.today(any(), refresh: any(named: 'refresh')),
    ).thenAnswer((_) async => ++calls == 1 ? Ok(day) : answer.future);
    when(() => slow.setAttendance(any(), any())).thenAnswer((call) async {
      final id = call.positionalArguments[0] as String;
      final status = call.positionalArguments[1] as AppointmentStatus;
      return Ok(
        day.appointments.firstWhere((a) => a.id == id).copyWith(status: status),
      );
    });
    final c = TodayCubit(slow, emergencies, clock);
    await c.load('hawalli');
    final refresh = c.refresh();
    await c.markAttendance('a-1031', AppointmentStatus.attended);
    answer.complete(Ok(day));
    await refresh;
    final marked = c.state.appointments.firstWhere((a) => a.id == 'a-1031');
    expect(marked.status, AppointmentStatus.attended);
    await c.close();
  });
}
