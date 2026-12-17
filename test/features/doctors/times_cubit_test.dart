import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/appointment_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/catalogue_repository_impl.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/week_guard.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_cubit.dart';

import '../../helpers/disk_asset_bundle.dart';
import '../../helpers/shell_fakes.dart';

/// «أوقات المواعيد» on the mock clinic, Sunday 6 December 2026 at 2:20
/// pm. Dr Fahad: two app bookings and one phone booking on Monday.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TimesCubit cubit;
  final monday = DateTime(2026, 12, 7);

  setUp(() async {
    final store = FakeAppointmentDataSource(
      clock: FixedClock(),
      bundle: DiskAssetBundle(),
      latency: Duration.zero,
    );
    cubit = TimesCubit(
      CatalogueRepositoryImpl(store),
      AppointmentRepositoryImpl(store),
      FixedClock(),
    );
    await cubit.load('hawalli');
  });
  tearDown(() => cubit.close());

  test('opens on the first doctor with his bookings', () {
    expect(cubit.state.status, LoadStatus.ready);
    expect(cubit.state.selectedId, 'd-fahad');
    expect(cubit.state.upcoming, isNotEmpty);
    expect(cubit.state.leaves, isEmpty);
  });

  test('another doctor brings their own leave', () async {
    await cubit.select('d-noura');
    expect(cubit.state.doctor!.id, 'd-noura');
    final leave = cubit.state.leaves.single;
    expect(leave.oneDay, isTrue);
    expect(leave.from, DateTime(2026, 12, 9));
  });

  test('a week edit is saved at once as a draft', () async {
    expect(cubit.removeStart(3, 960), isNull);
    expect(cubit.state.week[3].starts, isNot(contains(960)));
    await pumpEventQueue();
    expect(cubit.state.drafts, 1);
    expect(cubit.state.revision, 1);
  });

  test('booked starts and days are refused', () {
    // Monday 4:30 pm is booked.
    expect(cubit.removeStart(1, 990), WeekRefusal.booked);
    expect(cubit.replaceStart(1, 990, 1000), WeekRefusal.booked);
    expect(cubit.setWorking(1, working: false), WeekRefusal.booked);
    expect(cubit.state.drafts, 0);
  });

  test('the bookings on a leave split by how they were made', () {
    final bookings = cubit.state.bookingsIn(monday, monday);
    expect(bookings.app, hasLength(2));
    expect(bookings.phone, hasLength(1));
  });

  test('cancelling leaves the phone booking and is not a draft', () async {
    expect(await cubit.cancelBookingsIn(monday, monday, 'إجازة'), isNull);
    final bookings = cubit.state.bookingsIn(monday, monday);
    expect(bookings.app, isEmpty);
    expect(bookings.phone, hasLength(1));
    expect(cubit.state.drafts, 0);
    expect(cubit.state.revision, 1);
  });

  test('a leave is added and deleted as drafts', () async {
    expect(await cubit.addLeave(monday, DateTime(2026, 12, 8)), isNull);
    final leave = cubit.state.leaves.single;
    expect(leave.covers(DateTime(2026, 12, 8, 20)), isTrue);
    expect(cubit.state.drafts, 1);
    expect(await cubit.deleteLeave(leave.id), isNull);
    expect(cubit.state.leaves, isEmpty);
    expect(cubit.state.drafts, 2);
  });

  test('a leave can\'t end before it starts', () async {
    final failure = await cubit.addLeave(monday, DateTime(2026, 12, 6));
    expect(failure?.code, 'leave_dates');
    expect(cubit.state.leaves, isEmpty);
  });

  test('a branch without doctors has none selected', () async {
    await cubit.load('salmiya');
    expect(cubit.state.status, LoadStatus.ready);
    expect(cubit.state.doctor, isNull);
  });
}
