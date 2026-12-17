import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_schedule_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/bootstrap_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

import '../../helpers/fake_http.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final sunday = DateTime(2027, 1, 3);
  late FakeHttpAdapter adapter;
  late BootstrapAppointmentDataSource source;
  late ApiScheduleDataSource schedule;

  setUp(() async {
    adapter = FakeHttpAdapter((request) {
      expect(request.method, 'GET');
      expect(request.path, '/bootstrap');
      expect(request.headers['Authorization'], 'Bearer token');
      return jsonResponse(200, _snapshot());
    });
    final (api, session) = await signedInApi(adapter);
    final workspace = WorkspaceRemoteDataSource(api, session);
    source = BootstrapAppointmentDataSource(workspace, const _Clock());
    schedule = ApiScheduleDataSource(workspace, const _Clock(), api);
  });

  TimetableCell cell(Timetable day, int hour, [String doctorId = '7']) =>
      day.rows.singleWhere((row) => row.at.hour == hour).cells[doctorId]!;

  test(
    'projects a published day with multiple bookings and remaining capacity',
    () async {
      final day = await source.day('1', sunday);
      expect(day.doctors.map((doctor) => doctor.id), ['7', '8']);
      expect(day.rows.map((row) => row.at.hour), [8, 10, 11, 12, 14]);
      expect(cell(day, 8).slots.single.kind, SlotKind.past);
      final time = cell(day, 10);
      expect(time.slots.map((slot) => slot.kind), [
        SlotKind.app,
        SlotKind.phone,
        SlotKind.free,
      ]);
      expect(time.slots.take(2).map((slot) => slot.appointment!.id), [
        '1',
        'phone:1',
      ]);
      expect(time.cancelled.single.id, '2');
      expect(time.bookings, 2);
      expect(cell(day, 10, '8').slots.single.kind, SlotKind.free);
      expect(cell(day, 11).slots.single.kind, SlotKind.closed);
      expect(cell(day, 12).slots.single.kind, SlotKind.free);
      expect(day.closed.single.id, '90');
      expect(day.rows.fold(0, (total, row) => total + row.bookings), 3);
      expect(adapter.paths, ['/bootstrap']);
    },
  );

  test(
    'uses the times exception and keeps bookings when leave covers it',
    () async {
      final override = await source.day('1', DateTime(2027, 1, 4));
      expect(override.rows.map((row) => row.at.hour), [13]);
      expect(cell(override, 13).slots.map((slot) => slot.kind), [
        SlotKind.app,
        SlotKind.free,
      ]);

      final leave = await source.day('1', DateTime(2027, 1, 10));
      expect(leave.rows.where((row) => row.at.hour == 16), isEmpty);
      expect(cell(leave, 10).slots.map((slot) => slot.kind), [
        SlotKind.app,
        SlotKind.phone,
      ]);
    },
  );

  test(
    'draft changes make availability neutral and range uses all returned dates',
    () async {
      adapter.respond = (_) => jsonResponse(200, _snapshot(dirty: true));
      final day = await source.day('1', sunday, refresh: true);
      expect(cell(day, 10).slots.last.kind, SlotKind.unverified);
      expect(cell(day, 12).slots.single.kind, SlotKind.unverified);
      final range = await source.range(
        '1',
        DateTime(2026, 6, 1),
        DateTime(2027, 6, 1),
      );
      expect(range.map((appointment) => appointment.id), [
        '22',
        '1',
        '2',
        'phone:1',
        '3',
        '4',
        '5',
        'phone:6',
        '21',
      ]);
      expect(adapter.paths, ['/bootstrap']);
    },
  );

  test(
    'opens the exact legacy block and keeps the separate phone booking',
    () async {
      adapter.respond = (request) {
        if (request.path == '/bootstrap') return jsonResponse(200, _snapshot());
        expect(request.method, 'DELETE');
        expect(request.path, '/phone-bookings/90');
        return emptyResponse();
      };
      final time = DateTime(2027, 1, 3, 11);
      await expectLater(
        schedule.openClosedSlot('1', '7', time, blockId: '1'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
      );
      await schedule.openClosedSlot('1', '7', time, blockId: '90');
      final day = await source.day('1', sunday);
      expect(day.closed, isEmpty);
      expect(cell(day, 11).slots.single.kind, SlotKind.free);
      expect(
        cell(day, 10).slots.any((slot) => slot.kind == SlotKind.phone),
        isTrue,
      );
      expect(adapter.paths, ['/bootstrap', '/phone-bookings/90']);
    },
  );
}

class _Clock implements Clock {
  const _Clock();

  @override
  DateTime now() => DateTime(2027, 1, 3, 9);
}

Map<String, String> _name(String value) => {'ar': value, 'en': value};

Map<String, Object?> _visit(
  int id, {
  int branchId = 1,
  int doctorId = 7,
  String day = '2027-01-03',
  String time = '10:00',
  String status = 'confirmed',
}) => {
  'id': id,
  'branchId': branchId,
  'doctorId': doctorId,
  'day': day,
  'time': time,
  'status': status,
  'patient': {'name': _name('Patient $id')},
};

Map<String, Object?> _snapshot({bool dirty = false}) => {
  'account': {'name': _name('Clinic'), 'updatedAt': 'account-v1'},
  'branches': [
    for (final id in [1, 2])
      {
        'id': id,
        'state': 'active',
        'published': true,
        'hasUnpublishedChanges': dirty,
        'updatedAt': 'branch-v1',
        'profile': {'name': _name('Branch $id')},
      },
  ],
  'doctors': [
    for (final (id, branch) in [(7, 1), (8, 1), (9, 2)])
      {
        'id': id,
        'branchId': branch,
        'name': _name('Doctor $id'),
        'weekly': [
          {
            'enabled': true,
            'times': ['08:00', '10:00', '11:00', '12:00'],
            'capacity': {'10:00': 3},
          },
        ],
        if (id == 7)
          'exceptions': [
            {
              'id': 44,
              'kind': 'times',
              'day': '2027-01-04',
              'times': ['13:00'],
              'capacity': {'13:00': 2},
            },
            {
              'id': 45,
              'kind': 'leave',
              'from': '2027-01-10',
              'to': '2027-01-10',
            },
            {
              'id': 46,
              'kind': 'times',
              'day': '2027-01-10',
              'times': ['16:00'],
            },
          ],
      },
  ],
  'appointments': [
    _visit(1),
    _visit(2, status: 'cancelled'),
    _visit(3, doctorId: 8, time: '14:00'),
    _visit(4, day: '2027-01-04', time: '13:00', status: 'not_attended'),
    _visit(5, day: '2027-01-10'),
    _visit(20, branchId: 2, doctorId: 9),
    _visit(21, day: '2027-06-01'),
    _visit(22, day: '2026-06-01', status: 'cancelled'),
  ],
  'blocked': [
    {
      'id': 90,
      'branchId': 1,
      'doctorId': 7,
      'day': '2027-01-03',
      'time': '11:00',
    },
    for (final (id, day) in [(1, '2027-01-03'), (6, '2027-01-10')])
      {
        'id': id,
        'branchId': 1,
        'doctorId': 7,
        'day': day,
        'time': '10:00',
        'patient': {'name': 'Caller $id'},
      },
  ],
};
