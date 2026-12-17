import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/text/bidi_isolate.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';

/// The badge of an appointment (R11, R64): a started one still
/// "Confirmed" reads «تحتاج حضور».
(String, StatusTone) appointmentStatus(Appointment a, DateTime now) =>
    switch (a.status) {
      AppointmentStatus.confirmed when a.needsAttendance(now) => (
        'appt_status_due'.tr(),
        StatusTone.warning,
      ),
      AppointmentStatus.confirmed => (
        'appt_status_confirmed'.tr(),
        StatusTone.info,
      ),
      AppointmentStatus.attended => (
        'appt_status_attended'.tr(),
        StatusTone.success,
      ),
      AppointmentStatus.notAttended => (
        'appt_status_not_attended'.tr(),
        StatusTone.neutral,
      ),
      AppointmentStatus.cancelled => (
        'appt_status_cancelled'.tr(),
        StatusTone.danger,
      ),
    };

/// «د. سارة العنزي، طب الأسنان العام»: the speciality, never a service
/// (R13).
/// In the interface language; each name is isolated, as the clinic may
/// type them in either language.
String doctorLine(Appointment a, AppFormat format) => 'appt_doctor_line'.tr(
  namedArgs: {
    'doctor': BidiIsolate.auto(a.doctorName.of(format.languageCode)),
    'speciality': BidiIsolate.auto(a.speciality.of(format.languageCode)),
  },
);

/// One sentence for screen readers: time, name, doctor, status (plan §12).
String appointmentLabel(Appointment a, DateTime now, AppFormat format) =>
    'appt_row_label'.tr(
      namedArgs: {
        'time': format.time(a.at),
        'name': a.patientName,
        'doctor': doctorLine(a, format),
        'status': appointmentStatus(a, now).$1,
      },
    );

/// DayProgress's last line: the next appointment and how long until it,
/// or that none is left (canvas Today).
String nextAppointmentLine(Appointment? next, DateTime now, AppFormat format) {
  if (next == null) return 'today_none_left'.tr();
  final minutes = next.at.difference(now).inMinutes.clamp(1, 24 * 60);
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  String h() => 'today_wait_hours'.plural(hours, args: [format.number(hours)]);
  String m() => 'today_wait_minutes'.plural(rest, args: [format.number(rest)]);
  final wait = hours == 0
      ? m()
      : rest == 0
      ? h()
      : 'today_wait_both'.tr(namedArgs: {'hours': h(), 'minutes': m()});
  return 'today_next'.tr(
    namedArgs: {
      'time': format.time(next.at),
      'name': next.patientName,
      'wait': wait,
    },
  );
}
