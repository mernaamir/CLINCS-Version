import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

import '../../helpers/fake_http.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHttpAdapter adapter;
  late ApiAppointmentDataSource source;
  var bootstraps = 0;

  setUp(() async {
    bootstraps = 0;
    adapter = FakeHttpAdapter((request) {
      if (request.path == '/bootstrap') {
        bootstraps++;
        return jsonResponse(200, _workspace);
      }
      throw StateError('Unexpected ${request.method} ${request.path}');
    });
    final (api, session) = await signedInApi(adapter);
    source = ApiAppointmentDataSource(
      api,
      WorkspaceRemoteDataSource(api, session),
      const _Clock(),
    );
  });

  Appointment first(DaySchedule day) =>
      day.appointments.firstWhere((a) => a.id == '1');

  test('today maps the contract for one branch and one Kuwait day', () async {
    final day = await source.today('1');
    expect(day.appointments.map((a) => a.id), ['2', '1']);
    expect(day.closedSlots, 2);
    final a = first(day);
    expect(a.number, 1);
    expect(a.at, DateTime(2027, 1, 15, 10));
    expect(a.status, AppointmentStatus.confirmed);
    expect(a.source, AppointmentSource.app);
    expect(a.version, 'v1');
    expect(a.patientName, 'سارة');
    expect(a.doctorName, const LocalizedName(ar: 'د. فهد', en: 'Dr Fahad'));
    // An empty side shows the other language (Q-13).
    expect(a.speciality, const LocalizedName(ar: 'Dentistry', en: 'Dentistry'));
    expect(a.gender, Gender.female);
    expect(a.phone, '50000001');
    expect(a.answers, [const MedicalAnswer(question: 'حساسية؟', yes: true)]);
    expect(a.reports, [const MedicalReport(title: 'xray.pdf', kind: 'PDF')]);
  });

  test('the snapshot is read once unless a refresh asks again', () async {
    await source.today('1');
    await source.today('1');
    expect(bootstraps, 1);
    await source.today('1', refresh: true);
    expect(bootstraps, 2);
  });

  test('attendance sends the revision and keeps the new one', () async {
    final sent = <Object?>[];
    adapter.respond = (request) {
      if (request.path == '/bootstrap') return jsonResponse(200, _workspace);
      expect(request.method, 'PUT');
      expect(request.path, '/appointments/1/attendance');
      sent.add(request.data);
      return jsonResponse(200, {'updatedAt': 'v${sent.length + 1}'});
    };
    final marked = await source.setAttendance(
      '1',
      AppointmentStatus.notAttended,
    );
    expect(marked.status, AppointmentStatus.notAttended);
    expect(marked.version, 'v2');
    expect(
      first(await source.today('1')).status,
      AppointmentStatus.notAttended,
    );

    await source.setAttendance('1', AppointmentStatus.confirmed);
    expect(sent, [
      {'updatedAt': 'v1', 'status': 'not_attended'},
      {'updatedAt': 'v2', 'status': 'confirmed'},
    ]);
  });

  test('a stale attendance answers 409', () async {
    adapter.respond = (request) => request.path == '/bootstrap'
        ? jsonResponse(200, _workspace)
        : jsonResponse(409, {'message': 'stale'});
    await expectLater(
      source.setAttendance('1', AppointmentStatus.attended),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
    );
    expect(first(await source.today('1')).status, AppointmentStatus.confirmed);
  });

  test(
    'an overlapping bootstrap keeps the confirmed attendance revision',
    () async {
      final bootstrap = Completer<ResponseBody>();
      final write = Completer<ResponseBody>();
      final requested = Completer<void>();
      final revisions = <Object?>[];
      await source.today('1');
      adapter.respond = (request) {
        if (request.path == '/bootstrap') return bootstrap.future;
        final data = request.data as Map<String, Object?>;
        revisions.add(data['updatedAt']);
        if (revisions.length == 1) {
          requested.complete();
          return write.future;
        }
        return jsonResponse(200, {'updatedAt': 'v3'});
      };

      final marking = source.setAttendance('1', AppointmentStatus.attended);
      await requested.future;
      final refresh = source.today('1', refresh: true);
      write.complete(jsonResponse(200, {'updatedAt': 'v2'}));
      await marking;
      bootstrap.complete(jsonResponse(200, _workspace));

      expect(first(await refresh).status, AppointmentStatus.attended);
      expect(first(await source.today('1')).version, 'v2');
      await source.setAttendance('1', AppointmentStatus.confirmed);
      expect(revisions, ['v1', 'v2']);
    },
  );

  test('cancel sends the id and reason, and the day shows it', () async {
    Object? sent;
    adapter.respond = (request) {
      if (request.path == '/bootstrap') return jsonResponse(200, _workspace);
      expect(request.method, 'POST');
      expect(request.path, '/appointments/cancel');
      sent = request.data;
      return emptyResponse();
    };
    final cancelled = await source.cancel('1', 'الطبيب مسافر');
    expect(sent, {
      'ids': [1],
      'reason': 'الطبيب مسافر',
    });
    expect(cancelled.status, AppointmentStatus.cancelled);
    final a = first(await source.today('1'));
    expect(a.status, AppointmentStatus.cancelled);
    expect(a.cancelReason, 'الطبيب مسافر');
  });

  test('opening a phone booking time deletes it from the day', () async {
    adapter.respond = (request) {
      if (request.path == '/bootstrap') {
        return jsonResponse(200, {
          ..._workspace,
          'blocked': [
            ...(_workspace['blocked']! as List<Object?>),
            _phoneBooking,
          ],
        });
      }
      expect(request.method, 'DELETE');
      expect(request.path, '/phone-bookings/2');
      return emptyResponse();
    };
    final day = await source.today('1');
    expect(day.closedSlots, 2);
    final phone = day.appointments.singleWhere(
      (appointment) => appointment.isPhone,
    );
    expect(phone.id, 'phone:2');
    expect(phone.at, DateTime(2027, 1, 15, 14, 15));
    expect(phone.patientName, 'Phone patient');
    expect(phone.speciality.en, 'Dentistry');
    expect(phone.number, isNull);
    await expectLater(
      source.openPhoneSlot('2'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
    );
    await source.openPhoneSlot(phone.id);
    expect((await source.today('1')).appointments.map((a) => a.id), ['2', '1']);
  });

  test('an appointment missing from the snapshot is not sent', () async {
    await expectLater(
      source.setAttendance('99', AppointmentStatus.attended),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
    );
    expect(adapter.paths, ['/bootstrap']);
  });
}

class _Clock implements Clock {
  const _Clock();

  @override
  DateTime now() => DateTime(2027, 1, 15, 9);
}

Map<String, Object?> _appointment(
  int id,
  int branchId,
  String day,
  String time,
) => {
  'id': id,
  'branchId': branchId,
  'doctorId': 7,
  'specialityId': 3,
  'day': day,
  'time': time,
  'status': 'confirmed',
  'updatedAt': 'v1',
  'patient': {
    'id': 40 + id,
    'name': {'ar': 'سارة', 'en': 'Sara'},
    'civilId': '295010100001',
    'birthDate': '1990-01-15',
    'gender': 'female',
    'phone': '50000001',
    'medical': [
      {
        'question': {'ar': 'حساسية؟', 'en': 'Allergy?'},
        'answer': true,
      },
    ],
    'reports': [
      {'id': 5, 'name': 'xray.pdf'},
    ],
  },
};

final _workspace = {
  'account': {
    'name': {'ar': 'عيادة', 'en': 'Clinic'},
    'updatedAt': 'account-v1',
  },
  'branches': [
    for (final id in [1, 2])
      {
        'id': id,
        'state': 'active',
        'published': true,
        'hasUnpublishedChanges': false,
        'updatedAt': 'branch-v1',
        'profile': {
          'name': {'ar': 'فرع $id', 'en': 'Branch $id'},
          'departments': [
            {
              'id': 3,
              'name': {'ar': '', 'en': 'Dentistry'},
              'services': <Object?>[],
            },
          ],
        },
      },
  ],
  'doctors': [
    {
      'id': 7,
      'name': {'ar': 'د. فهد', 'en': 'Dr Fahad'},
    },
  ],
  'formerDoctors': <Object?>[],
  'appointments': [
    _appointment(1, 1, '2027-01-15', '10:00'),
    _appointment(2, 1, '2027-01-15', '09:30'),
    _appointment(3, 2, '2027-01-15', '10:00'),
    _appointment(4, 1, '2027-01-16', '10:00'),
  ],
  'blocked': [
    {'branchId': 1, 'day': '2027-01-15'},
    {'branchId': 1, 'day': '2027-01-15'},
    {'branchId': 1, 'day': '2027-01-16'},
    {'branchId': 2, 'day': '2027-01-15'},
  ],
  'newBookings': <Object?>[],
  'emergencies': <Object?>[],
};

const _phoneBooking = {
  'id': 2,
  'branchId': 1,
  'doctorId': 7,
  'day': '2027-01-15',
  'time': '14:15',
  'patient': {
    'name': 'Phone patient',
    'phone': '50000002',
    'birthDate': '1991-04-15',
    'specialityId': 3,
  },
};
