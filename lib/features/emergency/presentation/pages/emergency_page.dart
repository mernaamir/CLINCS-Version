import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/icons/app_icons.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_switch.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/empty_state.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/grouped_card.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/skeleton.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/entities/emergency_request.dart';

/// «طوارئ ٢٤/٧» for the selected branch, as the clinic saved it and as
/// patients see it now.
typedef EmergencyService = ({bool on, bool live});

/// «الطوارئ» (R57, R71, canvas Emergency and EmergencyOff): the branch's
/// «طوارئ ٢٤/٧» switch, then today's requests only, newest first (R56).
/// The data comes from the shell, which owns the branch and today's
/// requests.
class EmergencyPage extends StatelessWidget {
  const EmergencyPage({
    required this.top,
    required this.status,
    required this.requests,
    required this.service,
    required this.onToggle,
    required this.onMark,
    required this.onRetry,
    this.failure,
    super.key,
  });

  /// The branch status bar: «حدّث وانشر» appears there after a change.
  final Widget top;
  final LoadStatus status;
  final Failure? failure;
  final List<EmergencyRequest> requests;
  final EmergencyService service;

  /// Saves the switch as a draft; returns the failure, if any.
  final Future<Failure?> Function({required bool on}) onToggle;

  /// Arrived, not arrived, or back to new; saved at once (R71).
  final Future<Failure?> Function(String id, EmergencyStatus status) onMark;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final body = switch (status) {
      LoadStatus.loading => const [_Loading()],
      LoadStatus.failure => [
        EmptyState(
          icon: AppIcons.alert,
          title: failure.messageOrUnknown,
          actionLabel: 'common_retry'.tr(),
          onAction: onRetry,
        ),
      ],
      LoadStatus.ready => _requests(context),
    };
    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.s24),
      children: [
        top,
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screenGutter,
            AppSpacing.s16,
            AppSpacing.screenGutter,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s16,
            children: [
              _ServiceCard(service: service, onToggle: onToggle),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s10,
                children: body,
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _requests(BuildContext context) {
    final texts = context.texts;
    final format = AppFormat.of(context);
    final fresh = requests.where((r) => r.isNew).length;
    final heading = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: AppSpacing.s8,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                'emerg_requests_title'.tr(),
                style: texts.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.navy,
                ),
              ),
            ),
          ),
          if (requests.isNotEmpty)
            Text(
              'emerg_summary'.tr(
                namedArgs: {
                  'requests': 'emerg_requests'.plural(
                    requests.length,
                    args: [format.number(requests.length)],
                  ),
                  'new': format.number(fresh),
                },
              ),
              style: texts.caption,
            ),
        ],
      ),
    );
    if (requests.isEmpty) {
      return [
        heading,
        EmptyState(
          icon: AppIcons.emergency,
          title: 'emerg_empty'.tr(),
          // Canvas EmergencyOff: why there are none while patients can't
          // see the service.
          message: service.live ? null : 'emerg_empty_off'.tr(),
        ),
      ];
    }
    return [
      heading,
      GroupedCard(
        children: [
          for (final r in requests) _RequestRow(request: r, onMark: onMark),
        ],
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s2),
        child: Text('emerg_past_note'.tr(), style: texts.caption),
      ),
    ];
  }
}

/// The «طوارئ ٢٤/٧» card: its state in words, the switch and the note.
class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onToggle});

  final EmergencyService service;
  final Future<Failure?> Function({required bool on}) onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final pending = service.on != service.live;
    final (text, color) = switch ((service.on, pending)) {
      (true, false) => ('emerg_on'.tr(), colors.success),
      (false, false) => ('emerg_off'.tr(), colors.muted),
      (true, true) => ('emerg_on_pending'.tr(), colors.warning),
      (false, true) => ('emerg_off_pending'.tr(), colors.warning),
    };
    return Semantics(
      container: true,
      label: 'emerg_service'.tr(),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s16,
          AppSpacing.s14,
          AppSpacing.s8,
          AppSpacing.s14,
        ),
        decoration: BoxDecoration(
          color: context.scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s10,
          children: [
            Row(
              spacing: AppSpacing.s12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'emerg_title'.tr(),
                          style: texts.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.navy,
                          ),
                        ),
                      ),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          text,
                          style: texts.caption.copyWith(color: color),
                        ),
                      ),
                    ],
                  ),
                ),
                AppSwitch(
                  value: service.on,
                  label: 'emerg_title'.tr(),
                  // Canvas: an emergency switch that is on reads red.
                  activeColor: colors.danger,
                  onChanged: (on) => _toggle(context, on: on),
                ),
              ],
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: colors.neutralSoft)),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: AppSpacing.s10,
                  end: AppSpacing.s8,
                ),
                child: Text('emerg_note'.tr(), style: texts.caption),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggle(BuildContext context, {required bool on}) async {
    final failure = await onToggle(on: on);
    if (failure != null && context.mounted) {
      AppToast.show(context, message: failure.localizedMessage);
    }
  }
}

/// One request (R57): number and time, the patient, the holder of a
/// dependant, the contact number and its state. A new one has «وصل» and
/// «ما وصل»; a marked one has «تراجع».
class _RequestRow extends StatelessWidget {
  const _RequestRow({required this.request, required this.onMark});

  final EmergencyRequest request;
  final Future<Failure?> Function(String id, EmergencyStatus status) onMark;

  @override
  Widget build(BuildContext context) {
    final texts = context.texts;
    final format = AppFormat.of(context);
    final r = request;
    final (label, tone) = switch (r.status) {
      EmergencyStatus.newRequest => (
        'emerg_status_new'.tr(),
        StatusTone.danger,
      ),
      EmergencyStatus.arrived => (
        'emerg_status_arrived'.tr(),
        StatusTone.success,
      ),
      EmergencyStatus.notArrived => (
        'emerg_status_not_arrived'.tr(),
        StatusTone.neutral,
      ),
    };
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s16,
        AppSpacing.s14,
        AppSpacing.s16,
        AppSpacing.s14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: [
          MergeSemantics(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'today_emergency_meta'.tr(
                          namedArgs: {
                            'number': format.number(r.number),
                            'time': format.time(r.at),
                          },
                        ),
                        style: texts.micro,
                      ),
                      Text(
                        r.patientName,
                        style: texts.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (r.holderName != null)
                        Text(
                          'appt_dependant'.tr(
                            namedArgs: {
                              'holder': r.holderName!,
                              'relation': r.holderRelation ?? '',
                            },
                          ),
                          style: texts.caption,
                        ),
                      if (r.phone != null)
                        Text(
                          format.phone(r.phone!),
                          style: texts.caption.copyWith(
                            color: context.scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                StatusBadge(label: label, tone: tone),
              ],
            ),
          ),
          if (r.isNew)
            Row(
              spacing: AppSpacing.s8,
              children: [
                Expanded(
                  child: AppButton(
                    label: 'today_emergency_arrived'.tr(),
                    variant: AppButtonVariant.success,
                    size: AppButtonSize.medium,
                    onPressed: () => _mark(context, EmergencyStatus.arrived),
                  ),
                ),
                Expanded(
                  child: AppButton(
                    label: 'today_emergency_not_arrived'.tr(),
                    variant: AppButtonVariant.neutral,
                    size: AppButtonSize.medium,
                    onPressed: () => _mark(context, EmergencyStatus.notArrived),
                  ),
                ),
              ],
            )
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: 'common_undo'.tr(),
                variant: AppButtonVariant.tertiary,
                size: AppButtonSize.small,
                expand: false,
                onPressed: () => _undo(context),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _mark(BuildContext context, EmergencyStatus status) async {
    final failure = await onMark(request.id, status);
    if (!context.mounted) return;
    final name = {'name': request.patientName};
    AppToast.show(
      context,
      message:
          failure?.localizedMessage ??
          (status == EmergencyStatus.arrived
              ? 'emerg_marked_arrived'.tr(namedArgs: name)
              : 'today_emergency_marked_not_arrived'.tr(namedArgs: name)),
      onUndo: failure == null
          ? () => onMark(request.id, EmergencyStatus.newRequest)
          : null,
    );
  }

  Future<void> _undo(BuildContext context) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final failure = await onMark(request.id, EmergencyStatus.newRequest);
    if (failure != null && context.mounted) {
      AppToast.show(context, message: failure.localizedMessage);
    }
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'common_loading'.tr(),
    child: const ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: [
          SkeletonBlock(height: 14, widthFactor: 0.3),
          SkeletonList(rows: 3),
        ],
      ),
    ),
  );
}
