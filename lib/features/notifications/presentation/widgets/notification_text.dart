import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/entities/clinic_notification.dart';

/// Title and body of an "Other" notification (canvas NotificationsOther).
(String, String) otherNotificationText(ClinicNotification n, AppFormat format) {
  final appointment = n.appointment;
  String number(int? value) => format.number(value ?? 0);
  final date = appointment == null ? '' : format.date(appointment.at);
  final time = appointment == null ? '' : format.time(appointment.at);
  return switch (n.kind) {
    NotificationKind.emergency => (
      'notif_emergency_title'.tr(
        namedArgs: {'number': number(n.emergencyNumber)},
      ),
      'notif_emergency_body'.tr(namedArgs: {'patient': n.patientName ?? ''}),
    ),
    NotificationKind.patientCancelled => (
      'notif_cancelled_title'.tr(
        namedArgs: {'number': number(appointment?.number)},
      ),
      'notif_cancelled_body'.tr(
        namedArgs: {
          'patient': appointment?.patientName ?? '',
          'date': date,
          'time': time,
        },
      ),
    ),
    NotificationKind.accountDeleted => (
      'notif_account_deleted_title'.tr(),
      'notif_account_deleted_body'.tr(
        namedArgs: {
          'number': number(appointment?.number),
          'date': date,
          'time': time,
        },
      ),
    ),
    NotificationKind.adminEmergencyOff => (
      'notif_emergency_off_title'.tr(),
      'notif_emergency_off_body'.tr(),
    ),
    NotificationKind.insuranceUpdated => (
      'notif_insurance_title'.tr(),
      'notif_insurance_body'.tr(),
    ),
    NotificationKind.adBooked => (
      'notif_ad_title'.tr(),
      'notif_ad_body'.tr(namedArgs: _adDays(n, format)),
    ),
    // Bookings show as appointment rows, never here.
    NotificationKind.booking => ('', ''),
  };
}

/// "5 to 11 November": the month once when both days share it.
Map<String, String> _adDays(ClinicNotification n, AppFormat format) {
  final from = n.adFrom;
  final to = n.adTo;
  if (from == null || to == null) return const {'from': '', 'to': ''};
  final sameMonth = from.year == to.year && from.month == to.month;
  return {
    'from': sameMonth ? format.number(from.day) : format.date(from),
    'to': format.date(to),
  };
}
