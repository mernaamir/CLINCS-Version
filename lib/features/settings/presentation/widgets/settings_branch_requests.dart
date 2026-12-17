import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_toast.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/confirm_sheet.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_state.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/widgets/branch_status.dart';

abstract final class SettingsBranchRequests {
  /// Sends one request, then says so (or why not).
  static Future<void> _send(
    BuildContext context,
    Future<Failure?> Function() request,
    String done,
  ) async {
    final failure = await request();
    if (!context.mounted) return;
    AppToast.show(context, message: failure?.localizedMessage ?? done);
  }

  static Future<void> _freeze(BuildContext context, String label) async {
    final cubit = context.read<BranchCubit>();
    final confirmed = await showConfirmSheet(
      context: context,
      title: 'settings_freeze_confirm_title'.tr(namedArgs: {'branch': label}),
      consequences: [
        'settings_freeze_confirm_1'.tr(),
        'settings_freeze_confirm_2'.tr(),
        'settings_freeze_confirm_3'.tr(),
        'settings_freeze_confirm_4'.tr(),
      ],
      confirmLabel: 'settings_freeze_confirm_send'.tr(),
      destructive: false,
    );
    if (!confirmed || !context.mounted) return;
    await _send(context, cubit.requestFreeze, 'settings_freeze_sent'.tr());
  }

  static Future<void> _delete(
    BuildContext context,
    String label, {
    required bool last,
  }) async {
    final cubit = context.read<BranchCubit>();
    final confirmed = await showConfirmSheet(
      context: context,
      title: last
          ? 'settings_delete_last_title'.tr()
          : 'settings_delete_confirm_title'.tr(namedArgs: {'branch': label}),
      consequences: last
          ? [
              'settings_delete_last_1'.tr(),
              'settings_delete_last_2'.tr(),
              'settings_delete_last_3'.tr(),
              'settings_delete_last_4'.tr(),
            ]
          : [
              'settings_delete_confirm_1'.tr(),
              'settings_delete_confirm_2'.tr(),
              'settings_delete_confirm_3'.tr(),
              'settings_delete_confirm_4'.tr(),
            ],
      confirmLabel: 'settings_delete_confirm_send'.tr(),
      warning: last
          ? 'settings_delete_last_warning'.tr(namedArgs: {'branch': label})
          : null,
      acknowledgement: last ? 'settings_delete_last_ack'.tr() : null,
      acknowledgementHint: last ? 'settings_delete_last_hint'.tr() : null,
    );
    if (!confirmed || !context.mounted) return;
    await _send(context, cubit.requestDelete, 'settings_delete_sent'.tr());
  }

  static List<Widget> sections(BuildContext context, BranchState state) {
    final name = state.clinicName;
    final branch = state.selected;
    if (branch == null || branch.isDeleted) return const [];
    final lastBranch =
        state.branches.where((item) => !item.isDeleted).length <= 1;
    final label = name == null
        ? ''
        : branchLabel(name, branch, context.locale.languageCode);
    final cubit = context.read<BranchCubit>();
    return [
      if (branch.lifecycle == BranchLifecycle.published) ...[
        const SizedBox(height: AppSpacing.cardGap),
        _FreezeSection(
          branch: branch,
          onRequest: () => _freeze(context, label),
          onCancel: () => _send(
            context,
            cubit.cancelFreeze,
            'settings_request_cancelled'.tr(),
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.cardGap),
      _DeleteSection(
        branch: branch,
        onRequest: () => _delete(context, label, last: lastBranch),
        onCancel: () => _send(
          context,
          cubit.cancelDelete,
          'settings_request_cancelled'.tr(),
        ),
      ),
    ];
  }
}

/// A section's title with the chip that says where its request stands.
class _RequestTitle extends StatelessWidget {
  const _RequestTitle({required this.title, this.badge, this.tone});

  final String title;
  final String? badge;
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.s8,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: context.texts.headline.copyWith(color: context.colors.ink),
          ),
        ),
      ),
      if (badge != null) StatusBadge(label: badge!, tone: tone!),
    ],
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.strong = false});

  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.texts.body.copyWith(
      color: context.colors.inkSoft,
      fontWeight: strong ? FontWeight.w600 : null,
    ),
  );
}

/// «أرسلتوا الطلب {date}…»: the day the request was sent, in words.
String _sent(
  BuildContext context,
  DateTime? sent,
  String Function(String date) note,
) => note(
  sent == null ? '' : AppFormat.of(context).date(sent, withWeekday: true),
);

class _FreezeSection extends StatelessWidget {
  const _FreezeSection({
    required this.branch,
    required this.onRequest,
    required this.onCancel,
  });

  final Branch branch;
  final VoidCallback onRequest;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final pending = branch.freeze == FreezeRequest.pending;
    final rejected = branch.freeze == FreezeRequest.rejected;
    return Container(
      decoration: BoxDecoration(
        color: context.scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          _RequestTitle(
            title: 'settings_freeze'.tr(),
            badge: pending
                ? 'settings_request_pending'.tr()
                : rejected
                ? 'settings_request_rejected'.tr()
                : null,
            tone: pending ? StatusTone.warning : StatusTone.danger,
          ),
          _Note('settings_freeze_desc'.tr()),
          if (pending || rejected)
            _Note(
              _sent(
                context,
                branch.freezeRequestedOn,
                pending
                    ? (d) => 'settings_freeze_pending_note'.tr(
                        namedArgs: {'date': d},
                      )
                    : (d) => 'settings_freeze_rejected_note'.tr(
                        namedArgs: {'date': d},
                      ),
              ),
              strong: true,
            ),
          if (pending)
            AppButton(
              label: 'settings_request_cancel'.tr(),
              variant: AppButtonVariant.neutral,
              size: AppButtonSize.small,
              expand: false,
              onPressed: onCancel,
            )
          else
            AppButton(
              label: rejected
                  ? 'settings_request_again'.tr()
                  : 'settings_freeze_action'.tr(),
              variant: AppButtonVariant.tertiary,
              size: AppButtonSize.small,
              expand: false,
              onPressed: onRequest,
            ),
        ],
      ),
    );
  }
}

class _DeleteSection extends StatelessWidget {
  const _DeleteSection({
    required this.branch,
    required this.onRequest,
    required this.onCancel,
  });

  final Branch branch;
  final VoidCallback onRequest;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final request = branch.request;
    final pending = request == BranchRequest.deletePending;
    final rejected = request == BranchRequest.deleteRejected;
    final approved = request == BranchRequest.deleteApproved;
    final approval = branch.approval;
    final format = AppFormat.of(context);
    return Container(
      decoration: BoxDecoration(
        color: context.scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          _RequestTitle(
            title: approved
                ? 'settings_delete_approved'.tr()
                : 'settings_delete'.tr(),
            badge: approved
                ? 'settings_request_approved'.tr()
                : pending
                ? 'settings_request_pending'.tr()
                : rejected
                ? 'settings_request_rejected'.tr()
                : null,
            tone: approved
                ? StatusTone.success
                : pending
                ? StatusTone.warning
                : StatusTone.danger,
          ),
          _Note(
            approved
                ? 'settings_delete_approved_note'.tr()
                : 'settings_delete_desc'.tr(),
          ),
          if (approved && approval != null)
            Column(
              spacing: AppSpacing.s6,
              children: [
                _Fact(
                  'settings_delete_remaining'.tr(),
                  'settings_delete_remaining_count'.plural(
                    approval.remaining,
                    args: [format.number(approval.remaining)],
                  ),
                ),
                _Fact(
                  'settings_delete_last'.tr(),
                  'settings_delete_last_value'.tr(
                    namedArgs: {
                      'date': format.date(approval.last, withWeekday: true),
                      'time': format.time(approval.last),
                    },
                  ),
                ),
              ],
            ),
          if (approved) _Note('settings_delete_approved_after'.tr()),
          if (pending || rejected)
            _Note(
              _sent(
                context,
                branch.requestedOn,
                pending
                    ? (d) => 'settings_delete_pending_note'.tr(
                        namedArgs: {'date': d},
                      )
                    : (d) => 'settings_delete_rejected_note'.tr(
                        namedArgs: {'date': d},
                      ),
              ),
              strong: true,
            ),
          if (pending || approved)
            AppButton(
              label: 'settings_request_cancel'.tr(),
              variant: AppButtonVariant.neutral,
              size: AppButtonSize.small,
              expand: false,
              onPressed: onCancel,
            )
          else
            AppButton(
              label: rejected
                  ? 'settings_request_again'.tr()
                  : 'settings_delete_action'.tr(),
              variant: AppButtonVariant.destructive,
              size: AppButtonSize.small,
              expand: false,
              onPressed: onRequest,
            ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.s12,
    children: [
      Text(
        label,
        style: context.texts.body.copyWith(color: context.colors.inkSoft),
      ),
      Expanded(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: context.texts.body.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}
