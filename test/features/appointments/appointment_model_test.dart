import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/features/appointments/data/models/appointment_model.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

void main() {
  Appointment parse(Map<String, Object?> json) =>
      AppointmentModel.fromApi(json, doctors: const {}, specialities: const {});

  const minimal = {
    'id': 12,
    'branchId': 1,
    'day': '2027-01-15',
    'time': '16:30',
    'status': 'not_attended',
    'patient': {
      'name': {'ar': '', 'en': 'Sara'},
    },
  };

  test('only the required fields: the rest stays empty', () {
    final a = parse(minimal);
    expect(a.id, '12');
    expect(a.at, DateTime(2027, 1, 15, 16, 30));
    expect(a.status, AppointmentStatus.notAttended);
    // Arabic when given, else English (Q-12).
    expect(a.patientName, 'Sara');
    expect(a.doctorId, isNull);
    expect(a.doctorName, const LocalizedName(ar: '', en: ''));
    expect(a.version, isNull);
    expect(a.answers, isEmpty);
    expect(a.reports, isEmpty);
    expect(a.cancelReason, isNull);
  });

  test('a cancelled one keeps its reason', () {
    final a = parse({
      ...minimal,
      'status': 'cancelled',
      'cancellation': {'by': 'clinic', 'on': '2027-01-14', 'reason': 'سفر'},
    });
    expect(a.status, AppointmentStatus.cancelled);
    expect(a.cancelReason, 'سفر');
  });

  test('keeps patient identity when a booking is updated', () {
    final a = parse({
      ...minimal,
      'patient': {
        'id': 42,
        'name': {'en': 'Sara'},
        'phone': null,
      },
    });
    expect(a.patientId, '42');
    expect(a.patientName, 'Sara');
    expect(a.phone, isNull);
    expect(a.copyWith(status: AppointmentStatus.attended).patientId, '42');
  });

  test('a report without an extension has no kind (Q-5)', () {
    final a = parse({
      ...minimal,
      'patient': {
        'name': {'ar': 'سارة', 'en': 'Sara'},
        'reports': [
          {'id': 1, 'name': 'scan'},
          {'id': 2, 'name': 'photo.final.jpg'},
        ],
      },
    });
    expect(a.reports.map((r) => r.kind), ['', 'JPG']);
  });

  test('every status reads back to the value it is sent as', () {
    for (final status in AppointmentStatus.values) {
      final value = AppointmentModel.statusValue(status);
      expect(parse({...minimal, 'status': value}).status, status);
    }
  });

  test('a broken appointment is a format error', () {
    expect(() => parse({...minimal, 'status': 'lost'}), throwsFormatException);
    expect(() => parse({...minimal, 'time': 'noon'}), throwsFormatException);
    expect(() => parse({'id': 1}), throwsFormatException);
  });
}
