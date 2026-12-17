import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/appointment_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/catalogue_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/delete_doctor/cubit/delete_doctor_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/week_guard.dart';

import '../../helpers/disk_asset_bundle.dart';
import '../../helpers/shell_fakes.dart';

/// Phase 8 logic on the mock clinic, Sunday 6 December 2026 at 2:20 pm.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAppointmentDataSource store;
  late CatalogueRepositoryImpl catalogue;

  setUp(() {
    store = FakeAppointmentDataSource(
      clock: FixedClock(),
      bundle: DiskAssetBundle(),
      latency: Duration.zero,
    );
    catalogue = CatalogueRepositoryImpl(store);
  });

  Future<Catalogue> read() async =>
      (await catalogue.catalogue('hawalli') as Ok<Catalogue>).value;

  const name = LocalizedName(ar: 'زراعة الأسنان', en: 'Dental implants');

  group('Week edits', () {
    const week = <WeekDay>[
      WeekDay(working: true, starts: [960, 990]),
      WeekDay(working: true, starts: [600]),
      WeekDay(),
      WeekDay(),
      WeekDay(),
      WeekDay(),
      WeekDay(),
    ];

    test('a start is kept once and in order', () {
      final next = week.addStart(0, 900).addStart(0, 960);
      expect(next.first.starts, [900, 960, 990]);
    });

    test('copying Sunday leaves the days off alone', () {
      final next = week.copySunday();
      expect(next[1].starts, [960, 990]);
      expect(next[2], const WeekDay());
    });

    test('a day off offers no start', () {
      expect(week.setWorking(0, working: false).activeStarts(0), isEmpty);
    });

    test('a leave covers its first and last date', () {
      final leave = Leave(
        id: 'l',
        doctorId: 'd',
        from: DateTime(2026, 12, 8),
        to: DateTime(2026, 12, 10),
      );
      expect(leave.covers(DateTime(2026, 12, 10, 20)), isTrue);
      expect(leave.covers(DateTime(2026, 12, 11)), isFalse);
      expect(leave.oneDay, isFalse);
    });
  });

  group('WeekGuard', () {
    late WeekGuard guard;

    // Dr Fahad's first booking: Monday 7 December, 4:30 pm.
    setUp(
      () async => guard = WeekGuard(await store.upcoming('hawalli', 'd-fahad')),
    );

    test('knows the booked start and its day', () {
      expect(guard.isBooked(1, 990), isTrue);
      expect(guard.isBooked(1, 960), isFalse);
      expect(guard.dayHasBookings(1), isTrue);
    });

    test('copying Sunday is refused when it drops a booked start', () {
      final week = [
        const WeekDay(working: true, starts: [960]),
        const WeekDay(working: true, starts: [990]),
        ...emptyWeek.skip(2),
      ];
      expect(guard.copyLosesBooking(week), isTrue);
      expect(
        guard.copyLosesBooking(
          // Monday's booked starts: 4:30, 5:00 and 7:00 pm.
          week.addStart(0, 990).addStart(0, 1020).addStart(0, 1140),
        ),
        isFalse,
      );
    });
  });

  group('DoctorsCubit', () {
    late DoctorsCubit cubit;

    setUp(() async {
      cubit = DoctorsCubit(catalogue);
      await cubit.load('hawalli');
    });
    tearDown(() => cubit.close());

    test('loads five specialities with the first one open', () {
      expect(cubit.state.status, LoadStatus.ready);
      expect(cubit.state.catalogue.specialities, hasLength(5));
      expect(cubit.state.expanded, {'s-ortho'});
    });

    test('an addition is a draft and opens the new speciality', () async {
      expect(await cubit.addSpeciality(name), isNull);
      final added = cubit.state.catalogue.specialities.last;
      expect(added.name, name);
      expect(cubit.state.expanded, contains(added.id));
      expect(cubit.state.drafts, 1);
      expect(cubit.state.revision, 1);
    });

    test('a removal is not a draft', () async {
      expect(await cubit.deleteService('s-ortho', 'v-metal'), isNull);
      expect(cubit.state.drafts, 0);
      expect(cubit.state.revision, 1);
      // Dr Fahad no longer gives it.
      final fahad = cubit.state.catalogue.doctor('d-fahad')!;
      expect(
        fahad.membershipIn('s-ortho')!.serviceIds,
        isNot(contains('v-metal')),
      );
    });

    test('a speciality with doctors is not deleted', () async {
      final failure = await cubit.deleteSpeciality('s-ortho');
      expect(failure?.code, 'speciality_has_doctors');
      expect(await cubit.deleteSpeciality('s-surgery'), isNull);
      expect(cubit.state.catalogue.speciality('s-surgery'), isNull);
    });

    test('a doctor keeps at least one speciality', () async {
      expect(await cubit.unlink('d-fahad', 's-ortho'), isNull);
      final failure = await cubit.unlink('d-fahad', 's-cosmetic');
      expect(failure?.code, 'last_speciality');
    });

    test('linking twice is refused', () async {
      const m = Membership(specialityId: 's-surgery', serviceIds: ['v-wisdom']);
      expect(await cubit.link('d-sara', m), isNull);
      expect((await cubit.link('d-sara', m))?.code, 'already_in_speciality');
      expect(cubit.state.catalogue.doctorsIn('s-surgery'), hasLength(1));
    });
  });

  group('DeleteDoctorCubit', () {
    late DeleteDoctorCubit cubit;

    setUp(() async {
      cubit = DeleteDoctorCubit(catalogue, AppointmentRepositoryImpl(store));
      await cubit.load('hawalli', 'd-fahad');
    });
    tearDown(() => cubit.close());

    test('lists Dr Fahad\'s upcoming bookings, earliest first', () {
      final upcoming = cubit.state.upcoming;
      expect(upcoming, isNotEmpty);
      final times = upcoming.map((a) => a.at).toList();
      expect(times, orderedEquals([...times]..sort()));
      expect(upcoming.map((a) => a.patientName), contains('حصة الدوسري'));
      expect(cubit.state.canDelete, isFalse);
    });

    test('the delete waits until every booking is cancelled', () async {
      expect((await cubit.delete())?.code, 'doctor_has_bookings');
      expect(await cubit.cancelAll('الطبيب ما عاد يداوم.'), isNull);
      expect(cubit.state.upcoming, isEmpty);
      expect(cubit.state.canDelete, isTrue);
      expect(await cubit.delete(), isNull);
      expect((await read()).doctor('d-fahad'), isNull);
    });
  });

  group('DoctorFormCubit', () {
    Future<DoctorFormCubit> create() async {
      final c = await read();
      return DoctorFormCubit.create(
        catalogue,
        branchId: 'hawalli',
        catalogue: c,
        specialityId: 's-surgery',
      );
    }

    void fill(DoctorFormCubit cubit) {
      cubit
        ..setField(DoctorField.nameAr, ' يوسف الكندري ')
        ..setField(DoctorField.nameEn, 'Yousef Alkandari')
        ..setField(DoctorField.titleAr, 'أخصائي')
        ..setField(DoctorField.titleEn, 'Specialist')
        ..setField(DoctorField.bioAr, 'أخصائي جراحة فم.')
        ..setField(DoctorField.bioEn, 'Oral surgery specialist.')
        ..setGender(Gender.male);
    }

    test('blank or whitespace fields block the save', () async {
      final cubit = await create();
      cubit.setField(DoctorField.nameAr, '   ');
      expect(await cubit.save(), isNull);
      expect(cubit.state.block, isA<MissingFields>());
      expect(cubit.state.showErrors, isTrue);
      expect(cubit.state.isMissing(DoctorField.nameAr), isTrue);
      expect(cubit.state.genderMissing, isTrue);
      await cubit.close();
    });

    test('a half-written certificate blocks the save', () async {
      final cubit = await create();
      fill(cubit);
      cubit
        ..addCertificate()
        ..setCertificate(0, ar: 'بكالوريوس طب الأسنان');
      expect(
        cubit.state.block,
        const PartialCertificate(number: 1, missingEn: true),
      );
      cubit.setCertificate(0, en: 'Bachelor of Dental Surgery');
      expect(cubit.state.block, isNull);
      await cubit.close();
    });

    test('saves trimmed values; the store gives the id', () async {
      final cubit = await create();
      fill(cubit);
      cubit
        ..setWorking(0, working: true)
        ..addStart(0, 960)
        ..addCertificate();
      final saved = await cubit.save();
      expect(saved, isNotNull);
      expect(saved!.id, isNotEmpty);
      expect(saved.name.ar, 'يوسف الكندري');
      // An empty certificate is dropped, not saved.
      expect(saved.certificates, isEmpty);
      expect(saved.week.first.starts, [960]);
      expect(saved.memberships.single.specialityId, 's-surgery');
      await cubit.close();
    });

    test('Dr Fahad\'s booked starts can\'t change', () async {
      final c = await read();
      final cubit = DoctorFormCubit.edit(
        catalogue,
        branchId: 'hawalli',
        catalogue: c,
        doctor: c.doctor('d-fahad')!,
      );
      await cubit.load();
      // Monday 7 December, 4:30 pm.
      expect(cubit.isBooked(1, 990), isTrue);
      expect(cubit.removeStart(1, 990), WeekRefusal.booked);
      expect(cubit.replaceStart(1, 990, 1000), WeekRefusal.booked);
      expect(cubit.setWorking(1, working: false), WeekRefusal.booked);
      expect(cubit.state.week[1].starts, contains(990));
      // A free start goes.
      expect(cubit.removeStart(1, 1200), isNull);
      expect(cubit.state.week[1].starts, isNot(contains(1200)));
      await cubit.close();
    });
  });
}
