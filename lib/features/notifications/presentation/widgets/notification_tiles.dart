import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/text/relative_time.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/entities/clinic_notification.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/widgets/notification_text.dart';

/// A new booking (canvas NotificationsAppointments): patient and time, who
/// booked and how to reach them, the appointment, and the doctor. Unread
/// rows carry a blue dot and a tint.
class AppointmentNotificationTile extends StatelessWidget {
  const AppointmentNotificationTile({
    required this.notification,
    required this.now,
    required this.onTap,
    super.key,
  });

  final ClinicNotification notification;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final colors = context.colors;
    final texts = context.texts;
    final a = notification.appointment!;
    final unread = !notification.read;
    final phone = a.phone == null ? null : format.phone(a.phone!);
    final contact = a.holderName != null && a.holderRelation != null
        ? 'notif_holder'.tr(
            namedArgs: {
              'name': a.holderName!,
              'relation': a.holderRelation!,
              'phone': phone ?? '',
            },
          )
        : phone;
    final lines = [
      ?contact,
      'notif_appointment_line'.tr(
        namedArgs: {
          'number': format.number(a.number),
          'date': format.date(a.at, withWeekday: true),
          'time': format.time(a.at),
        },
      ),
      if (a.doctorName != null)
        'notif_doctor_line'.tr(
          namedArgs: {
            'doctor': a.doctorName!,
            'speciality': a.speciality ?? '',
          },
        ),
    ];
    return _TileFrame(
      unread: unread,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s2,
        children: [
          _TitleRow(
            title: a.patientName ?? '',
            time: relativeTime(notification.at, now, format),
            unread: unread,
          ),
          for (final line in lines)
            Text(line, style: texts.caption.copyWith(color: colors.inkSoft)),
        ],
      ),
    );
  }
}

/// Any other notification (canvas NotificationsOther): an icon tile, the
/// title and time, and one line of detail.
class OtherNotificationTile extends StatelessWidget {
  const OtherNotificationTile({
    required this.notification,
    required this.now,
    required this.onTap,
    super.key,
  });

  final ClinicNotification notification;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final format = AppFormat.of(context);
    final colors = context.colors;
    final (title, body) = otherNotificationText(notification, format);
    final (icon, fill, ink) = switch (notification.kind) {
      NotificationKind.emergency => (
        AppIcons.emergency,
        colors.dangerSoft,
        colors.danger,
      ),
      NotificationKind.patientCancelled => (
        AppIcons.dateCancelled,
        colors.warningSoft,
        colors.warning,
      ),
      NotificationKind.accountDeleted => (
        AppIcons.accountRemoved,
        colors.neutralSoft,
        colors.inkSoft,
      ),
      NotificationKind.adminEmergencyOff => (
        AppIcons.emergencyOff,
        colors.neutralSoft,
        colors.inkSoft,
      ),
      NotificationKind.insuranceUpdated => (
        AppIcons.insurance,
        colors.primarySoft,
        colors.navy,
      ),
      NotificationKind.adBooked || NotificationKind.booking => (
        AppIcons.ad,
        colors.primarySoft,
        colors.navy,
      ),
    };
    final unread = !notification.read;
    return _TileFrame(
      unread: unread,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s12,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(AppRadius.control),
              ),
              child: Icon(icon, size: 18, color: ink),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s2,
              children: [
                _TitleRow(
                  title: title,
                  time: relativeTime(notification.at, now, format),
                  unread: unread,
                ),
                Text(
                  body,
                  style: context.texts.caption.copyWith(color: colors.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TileFrame extends StatelessWidget {
  const _TileFrame({
    required this.unread,
    required this.onTap,
    required this.child,
  });

  final bool unread;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      container: true,
      button: true,
      // Read before the rest, so the state is heard first.
      label: unread ? 'notif_unread'.tr() : null,
      child: Material(
        color: unread ? colors.primarySoft : context.scheme.surface,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.s14,
              AppSpacing.s12,
              AppSpacing.s14,
              AppSpacing.s12,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s8,
              children: [
                // The unread dot keeps its place when read, so rows align.
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 7),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: unread ? context.scheme.primary : null,
                    ),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({
    required this.title,
    required this.time,
    required this.unread,
  });

  final String title;
  final String time;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.s8,
      children: [
        Text(
          title,
          style: texts.body.copyWith(
            fontWeight: unread ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        Text(time, style: texts.micro.copyWith(color: context.colors.muted)),
      ],
    );
  }
}
