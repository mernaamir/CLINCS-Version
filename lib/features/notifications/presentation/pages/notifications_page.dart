import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/grouped_card.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/header_layout.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/nested_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/segmented_control.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/entities/clinic_notification.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/widgets/notification_tiles.dart';

enum NotificationsTab { appointments, other }

/// The selected branch's notifications (canvas NotificationsAppointments,
/// NotificationsOther). Opening one marks it read (KB).
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    required this.branchId,
    required this.branchLabel,
    required this.now,
    required this.onOpenEmergency,
    super.key,
  });

  final String? branchId;

  /// "[clinic] – [branch]" under the title.
  final String branchLabel;
  final DateTime Function() now;

  /// An emergency notification opens the Emergency tab. Other types open
  /// their pages once those are built; for now they are marked read.
  final VoidCallback onOpenEmergency;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  var _tab = NotificationsTab.appointments;

  @override
  Widget build(BuildContext context) => HeaderLayout(
    header: NestedHeader(
      title: 'header_notifications'.tr(),
      subtitle: widget.branchLabel,
    ),
    body: BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) => switch (state.status) {
        LoadStatus.loading => const Padding(
          padding: EdgeInsets.all(AppSpacing.s16),
          child: SkeletonList(),
        ),
        LoadStatus.failure => _Failure(state: state),
        LoadStatus.ready => _list(context, state),
      },
    ),
  );

  Widget _list(BuildContext context, NotificationsState state) {
    final now = widget.now();
    final all = state.forBranch(widget.branchId);
    final appointments = [
      for (final n in all)
        if (n.kind.isAppointment) n,
    ];
    final other = [
      for (final n in all)
        if (!n.kind.isAppointment) n,
    ];
    int unread(List<ClinicNotification> list) =>
        list.where((n) => !n.read).length;
    final cubit = context.read<NotificationsCubit>();

    void open(ClinicNotification n) {
      cubit.markRead(n.id);
      if (n.kind == NotificationKind.emergency) widget.onOpenEmergency();
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        if (state.permission == PushPermission.denied) ...[
          const _DeviceOffBanner(),
          const SizedBox(height: AppSpacing.s12),
        ],
        SegmentedControl<NotificationsTab>(
          semanticLabel: 'notif_tabs_label'.tr(),
          options: [
            (NotificationsTab.appointments, 'notif_tab_appointments'.tr()),
            (NotificationsTab.other, 'notif_tab_other'.tr()),
          ],
          counts: {
            NotificationsTab.appointments: unread(appointments),
            NotificationsTab.other: unread(other),
          },
          selected: _tab,
          onChanged: (tab) => setState(() => _tab = tab),
        ),
        const SizedBox(height: AppSpacing.s14),
        ...switch (_tab) {
          NotificationsTab.appointments => [
            Text(
              'notif_appointments_caption'.tr(),
              style: context.texts.caption,
            ),
            const SizedBox(height: AppSpacing.s10),
            if (appointments.isEmpty)
              const _Empty()
            else
              GroupedCard(
                children: [
                  for (final n in appointments)
                    AppointmentNotificationTile(
                      notification: n,
                      now: now,
                      onTap: () => open(n),
                    ),
                ],
              ),
          ],
          NotificationsTab.other => _otherGroups(other, now, open),
        },
      ],
    );
  }

  List<Widget> _otherGroups(
    List<ClinicNotification> other,
    DateTime now,
    void Function(ClinicNotification) open,
  ) {
    if (other.isEmpty) return const [_Empty()];
    // ASSUMPTION(design): the canvas draws "Today" and "From the admin"
    // only; branch notifications from earlier days follow today's with no
    // heading until a design exists (STATUS D-019).
    final fromBranch = [
      for (final n in other)
        if (!n.kind.isFromAdmin) n,
    ];
    final today = [
      for (final n in fromBranch)
        if (isSameDay(n.at, now)) n,
    ];
    final earlier = [
      for (final n in fromBranch)
        if (!isSameDay(n.at, now)) n,
    ];
    final admin = [
      for (final n in other)
        if (n.kind.isFromAdmin) n,
    ];
    Widget card(List<ClinicNotification> list) => GroupedCard(
      children: [
        for (final n in list)
          OtherNotificationTile(
            notification: n,
            now: now,
            onTap: () => open(n),
          ),
      ],
    );
    return [
      if (today.isNotEmpty) ...[
        _GroupTitle('notif_group_today'.tr()),
        card(today),
      ],
      if (earlier.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.s12),
        card(earlier),
      ],
      if (admin.isNotEmpty) ...[
        if (fromBranch.isNotEmpty) const SizedBox(height: AppSpacing.s16),
        _GroupTitle('notif_group_admin'.tr()),
        card(admin),
      ],
    ];
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: AppSpacing.s2,
      bottom: AppSpacing.s8,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: context.texts.label.copyWith(color: context.colors.muted),
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => EmptyState(
    icon: AppIcons.notifications,
    // ASSUMPTION(design): the canvas gives this empty state a title only
    // (STATUS D-019).
    title: 'notif_empty'.tr(),
  );
}

class _Failure extends StatelessWidget {
  const _Failure({required this.state});

  final NotificationsState state;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.s16),
    children: [
      EmptyState(
        icon: AppIcons.alert,
        title: state.failure.messageOrUnknown,
        actionLabel: 'common_retry'.tr(),
        onAction: () => context.read<NotificationsCubit>().load(),
      ),
    ],
  );
}

/// Shown while the device blocks this app's alerts (canvas NotifDenied).
class _DeviceOffBanner extends StatelessWidget {
  const _DeviceOffBanner();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s14),
        decoration: BoxDecoration(
          color: colors.warningSoft,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            Row(
              spacing: AppSpacing.s8,
              children: [
                Icon(
                  AppIcons.notificationsOff,
                  size: 18,
                  color: colors.warning,
                ),
                Expanded(
                  child: Text(
                    'notif_device_off_title'.tr(),
                    style: texts.body.copyWith(
                      color: colors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              'notif_device_off_body'.tr(),
              style: texts.caption.copyWith(color: colors.inkSoft),
            ),
            AppButton(
              label: 'notif_device_off_action'.tr(),
              size: AppButtonSize.medium,
              variant: AppButtonVariant.outlined,
              onPressed: () async {
                final cubit = context.read<NotificationsCubit>();
                final result = await cubit.openSettings();
                if (result == PushPermission.granted && context.mounted) {
                  AppToast.show(
                    context,
                    message: 'notif_device_on_from_settings'.tr(),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
