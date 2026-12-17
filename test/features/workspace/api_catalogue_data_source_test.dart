import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/appointment_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/catalogue_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/delete_doctor/cubit/delete_doctor_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/cubit/doctor_form_state.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_cubit.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_catalogue_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

import '../../helpers/fake_http.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHttpAdapter adapter;
  late WorkspaceRemoteDataSource workspace;
  late ApiCatalogueDataSource source;
  late CatalogueRepositoryImpl catalogue;
  late AppointmentRepositoryImpl appointments;
  final writes = <({String method, String path, Object? body})>[];
  late List<Map<String, Object?>> exceptions;
  late List<Map<String, Object?>> bookings;
  late int version;

  setUp(() async {
    writes.clear();
    exceptions = [];
    bookings = [];
    version = 1;
    adapter = FakeHttpAdapter((request) {
      if (request.path == '/bootstrap') {
        return jsonResponse(200, _snapshot('v$version', exceptions, bookings));
      }
      writes.add((
        method: request.method,
        path: request.path,
        body: request.data,
      ));
      if (request.path == '/appointments/cancel') {
        final body = request.data as Map<String, Object?>;
        bookings.removeWhere(
          (item) => (body['ids']! as List<int>).contains(item['id']),
        );
        return emptyResponse();
      }
      final body = request.data as Map<String, Object?>;
      expect(body['updatedAt'], 'v$version');
      if (request.path.endsWith('/exceptions') && request.method == 'POST') {
        exceptions.add({'id': 42, ...body});
      }
      return jsonResponse(200, {'id': 8, 'updatedAt': 'v${++version}'});
    });
    final (api, session) = await signedInApi(adapter);
    workspace = WorkspaceRemoteDataSource(api, session);
    source = ApiCatalogueDataSource(
      workspace,
      BranchWriter(api, workspace),
      const _Clock(),
    );
    catalogue = CatalogueRepositoryImpl(source);
    appointments = AppointmentRepositoryImpl(
      ApiAppointmentDataSource(api, workspace, const _Clock()),
    );
  });

  test(
    'retries a new doctor photo without saving the doctor or week again',
    () async {
      const url = 'https://cdn.test/doctor.png';
      final respond = adapter.respond;
      var attempts = 0;
      var refresh = false;
      adapter.respond = (request) {
        if (request.path == '/bootstrap' && refresh) {
          return jsonResponse(
            200,
            _snapshot('v$version', exceptions, bookings, photoUrl: url),
          );
        }
        if (!request.path.endsWith('/photo')) return respond(request);
        expect(request.method, 'POST');
        expect(request.path, '/branches/1/doctors/8/photo');
        final form = request.data as FormData;
        expect(form.fields.single.value, 'v3');
        expect(form.files.single.key, 'image');
        expect(form.files.single.value.filename, 'doctor.png');
        if (++attempts == 1) {
          return jsonResponse(422, {'message': 'invalid image'});
        }
        refresh = true;
        return jsonResponse(200, {'updatedAt': 'v${++version}'});
      };
      final form = DoctorFormCubit.create(
        catalogue,
        branchId: '1',
        catalogue: await source.catalogue('1'),
        specialityId: '3',
      );
      addTearDown(form.close);
      for (final field in DoctorField.values) {
        form.setField(field, field.name);
      }
      form.setGender(Gender.female);
      form.selectPhoto((
        name: 'doctor.png',
        bytes: Uint8List(1),
        mimeType: 'image/png',
      ));

      expect(await form.save(), isNull);
      expect(form.state.photoFailure, isA<ValidationFailure>());
      expect(form.state.saving, isFalse);
      expect((await form.save())?.photoUrl, url);
      expect((await source.catalogue('1')).doctor('8')!.photoUrl, url);
      expect(adapter.paths, [
        '/bootstrap',
        '/branches/1/doctors',
        '/branches/1/doctors/8/weekly',
        '/branches/1/doctors/8/photo',
        '/branches/1/doctors/8/photo',
        '/bootstrap',
      ]);
    },
  );

  test(
    'bootstrap groups flat services by their department and reads the weekly starts',
    () async {
      final doctor = (await source.catalogue('1')).doctors.single;
      expect(doctor.memberships, [
        const Membership(specialityId: '3', serviceIds: ['31']),
      ]);
      expect(
        doctor.week.first,
        const WeekDay(working: true, starts: [570], capacity: {570: 2}),
      );
      expect((await source.catalogue('2')).doctors, isEmpty);
    },
  );

  test('saving weekly times preserves the existing capacity', () async {
    final doctor = (await source.catalogue('1')).doctors.single;
    await source.saveWeek('1', doctor.id, [
      doctor.week.first.copyWith(starts: [570, 600]),
      ...doctor.week.skip(1),
    ]);
    final body = writes.single.body as Map<String, Object?>;
    final days = body['weekly']! as List<Map<String, Object?>>;
    expect(days.first, {
      'enabled': true,
      'times': ['09:30', '10:00'],
      'capacity': {'09:30': 2},
    });
  });

  test(
    'links the department first then updates only the doctor, keeping existing services',
    () async {
      await source.link(
        '1',
        '7',
        const Membership(specialityId: '4', serviceIds: ['41']),
      );
      expect(writes.map((item) => (item.method, item.path)), [
        ('POST', '/branches/1/doctors/7/departments/4'),
        ('PUT', '/branches/1/doctors/7'),
      ]);
      expect(writes.first.body, {'updatedAt': 'v1'});
      final body = writes.last.body! as Map<String, Object?>;
      final doctor = body['doctor']! as Map<String, Object?>;
      expect(doctor['specialities'], [3, 4]);
      expect(doctor['services'], [31, 41]);
      expect(
        (await source.catalogue(
          '1',
        )).doctor('7')!.membershipIn('4')!.serviceIds,
        ['41'],
      );
      expect((await workspace.branch('1')).hasChanges, isTrue);
    },
  );

  test(
    'a failed week can be retried without creating a second doctor',
    () async {
      final respond = adapter.respond;
      var failed = false;
      adapter.respond = (request) {
        if (request.path.endsWith('/weekly') && !failed) {
          failed = true;
          return jsonResponse(500, {});
        }
        return respond(request);
      };
      final form = DoctorFormCubit.create(
        catalogue,
        branchId: '1',
        catalogue: await source.catalogue('1'),
        specialityId: '3',
      );
      addTearDown(form.close);
      for (final field in DoctorField.values) {
        form.setField(field, field.name);
      }
      form.setGender(Gender.female);
      form.setWorking(0, working: true);
      form.addStart(0, 570);

      expect(await form.save(), isNull);
      expect(form.state.failure, isA<ServerFailure>());
      expect((await source.catalogue('1')).doctor('8')!.week, emptyWeek);
      expect((await form.save())!.id, '8');
      expect(writes.map((item) => (item.method, item.path)), [
        ('POST', '/branches/1/doctors'),
        ('PUT', '/branches/1/doctors/8'),
        ('PUT', '/branches/1/doctors/8/weekly'),
      ]);
      expect(writes.last.body, {
        'weekly': [
          {
            'enabled': true,
            'times': ['09:30'],
          },
          for (var index = 0; index < 6; index++)
            {'enabled': false, 'times': <String>[]},
        ],
        'updatedAt': 'v3',
      });
    },
  );

  test(
    'reloads to get the leave id and sends it to the correct doctor on removal',
    () async {
      final leave = await source.addLeave(
        '1',
        '7',
        DateTime(2027, 1, 16),
        DateTime(2027, 1, 17),
      );
      expect(leave.id, '42');
      expect(adapter.paths, [
        '/bootstrap',
        '/branches/1/doctors/7/exceptions',
        '/bootstrap',
      ]);
      expect(writes.single.body, {
        'kind': 'leave',
        'from': '2027-01-16',
        'to': '2027-01-17',
        'updatedAt': 'v1',
      });
      await source.deleteLeave('1', leave.id);
      expect(writes.last.method, 'DELETE');
      expect(writes.last.path, '/branches/1/doctors/7/exceptions');
      expect(writes.last.body, {'exceptionId': 42, 'updatedAt': 'v2'});
      expect(await source.leaves('1', '7'), isEmpty);
      expect((await workspace.branch('1')).hasChanges, isTrue);
    },
  );

  test('rapid week edits use the latest branch revision', () async {
    final respond = adapter.respond;
    final started = Completer<void>();
    final release = Completer<void>();
    adapter.respond = (request) async {
      if (request.path.endsWith('/weekly') && !started.isCompleted) {
        started.complete();
        await release.future;
      }
      return respond(request);
    };
    final times = TimesCubit(catalogue, appointments, const _Clock());
    addTearDown(times.close);
    await times.load('1');
    final saved = times.stream.firstWhere((state) => state.drafts == 2);

    times.addStart(0, 600);
    times.addStart(0, 630);
    await started.future;
    expect(
      adapter.paths.where((path) => path.endsWith('/weekly')),
      hasLength(1),
    );
    expect(times.state.week.first.starts, [570, 600, 630]);
    release.complete();
    await saved;

    expect(writes.map((item) => (item.body as Map)['updatedAt']), ['v1', 'v2']);
    expect((await source.catalogue('1')).doctor('7')!.week.first.starts, [
      570,
      600,
      630,
    ]);
  });

  test(
    'a new booking blocks doctor deletion until the confirmation flow cancels it',
    () async {
      final deletion = DeleteDoctorCubit(catalogue, appointments);
      addTearDown(deletion.close);
      await deletion.load('1', '7');
      expect(deletion.state.canDelete, isTrue);
      bookings.add(_booking);

      expect((await deletion.delete())?.code, 'doctor_has_bookings');
      expect(writes, isEmpty);
      expect(deletion.state.canDelete, isFalse);
      expect(await deletion.cancelAll('Doctor unavailable'), isNull);
      expect(deletion.state.canDelete, isTrue);
      expect(await deletion.delete(), isNull);
      expect(writes.map((item) => (item.method, item.path)), [
        ('POST', '/appointments/cancel'),
        ('DELETE', '/branches/1/doctors/7'),
      ]);
      expect((await source.catalogue('1')).doctors, isEmpty);
      expect((await workspace.branch('1')).hasChanges, isFalse);
    },
  );
}

class _Clock implements Clock {
  const _Clock();

  @override
  DateTime now() => DateTime(2027, 1, 15, 9);
}

const _name = {'ar': '', 'en': 'Name'};

Map<String, Object?> _snapshot(
  String version,
  List<Object?> exceptions,
  List<Object?> bookings, {
  String? photoUrl,
}) => {
  'account': {'name': _name, 'updatedAt': 'account-v1'},
  'branches': [
    {
      'id': 1,
      'state': 'active',
      'published': true,
      'hasUnpublishedChanges': false,
      'updatedAt': version,
      'profile': {
        'name': _name,
        'departments': [
          for (final id in [3, 4])
            {
              'id': id,
              'name': _name,
              'services': [
                {'id': id * 10 + 1, 'name': _name},
              ],
            },
        ],
      },
    },
  ],
  'doctors': [
    {
      'id': photoUrl == null ? 7 : 8,
      'photo': ?photoUrl,
      'branchId': 1,
      'name': _name,
      'specialities': [3],
      'services': [31, 41],
      'weekly': [
        {
          'enabled': true,
          'times': ['09:30'],
          'capacity': {'09:30': 2},
        },
      ],
      'exceptions': exceptions,
    },
  ],
  'appointments': bookings,
};

const _booking = {
  'id': 1,
  'branchId': 1,
  'doctorId': 7,
  'specialityId': 3,
  'day': '2027-01-16',
  'time': '10:00',
  'status': 'confirmed',
  'updatedAt': 'booking-v1',
  'patient': {'name': _name},
};
