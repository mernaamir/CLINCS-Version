import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:urclinic_clinic_app/core/design_system/app_spacing.dart';
import 'package:urclinic_clinic_app/core/design_system/app_theme_context.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';

/// The 13 branch states the status bar can show (plan §4, canvas
/// PublishBar).
enum BranchStatusKind {
  /// Saved edits not yet published.
  changes,

  /// Sent to the admin for review.
  review,

  /// Approved by the admin, waiting for "Publish".
  approved,

  /// Rejected by the admin.
  rejected,

  /// New branch not sent yet.
  draft,
  frozen,
  unfreezePending,
  unfreezeRejected,
  deletePending,
  deleteApproved,
  deleted,

  /// A deleted branch whose restore request waits for the admin.
  restorePending,

  /// The admin turned the restore request down.
  restoreRejected,
}

/// One branch status line under the header (canvas PublishBar): title in
/// the status colour, one line of explanation, and the next step. Shown on
/// Today, the clinic profile and the delete-approved page, as drawn
/// (owner decision 2026-12-06; the plan says "every page").
class PublishBar extends StatelessWidget {
  const PublishBar({
    required this.kind,
    required this.onAction,
    this.daysLeft,
    this.disabledReason,
    super.key,
  }) : assert(
         kind != BranchStatusKind.deleted || daysLeft != null,
         'A deleted branch shows the days left to restore it',
       );

  final BranchStatusKind kind;
  final VoidCallback onAction;
  final String? disabledReason;

  /// Days left to request a restore, already formatted ([deleted] only).
  final String? daysLeft;

  /// One status bar shows, the first of this order that applies (plan §8,
  /// a design decision). [BranchStatusKind.changes] is not in it: it shows
  /// under the status bar when the branch is published or frozen.
  static const order = [
    // A restore request shows in place of the deleted bar (canvas
    // BranchDeleted, with its request states).
    BranchStatusKind.restorePending,
    BranchStatusKind.restoreRejected,
    BranchStatusKind.deleted,
    BranchStatusKind.deleteApproved,
    // "Frozen with its states": a frozen branch with an unfreeze request
    // shows the request (canvas BranchUnfreeze), so the request comes first.
    BranchStatusKind.unfreezePending,
    BranchStatusKind.unfreezeRejected,
    BranchStatusKind.frozen,
    BranchStatusKind.deletePending,
    BranchStatusKind.rejected,
    BranchStatusKind.review,
    BranchStatusKind.approved,
    BranchStatusKind.draft,
  ];

  /// The bar to show from every state that applies, or null.
  static BranchStatusKind? pick(Iterable<BranchStatusKind> applying) {
    final set = applying.toSet();
    for (final kind in order) {
      if (set.contains(kind)) return kind;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final texts = context.texts;
    final (Color fill, Color ink, bool primaryAction) = switch (kind) {
      BranchStatusKind.changes => (colors.warningSoft, colors.warning, true),
      BranchStatusKind.approved => (colors.warningSoft, colors.warning, true),
      BranchStatusKind.draft => (colors.primarySoft, colors.navy, true),
      BranchStatusKind.review ||
      BranchStatusKind.unfreezePending ||
      BranchStatusKind.restorePending => (
        colors.primarySoft,
        colors.navy,
        false,
      ),
      BranchStatusKind.rejected ||
      BranchStatusKind.unfreezeRejected ||
      BranchStatusKind.restoreRejected ||
      BranchStatusKind.deletePending ||
      BranchStatusKind.deleteApproved => (
        colors.dangerSoft,
        colors.danger,
        false,
      ),
      BranchStatusKind.frozen ||
      BranchStatusKind.deleted => (colors.neutralSoft, colors.ink, false),
    };
    final (title, body, action) = _copy(kind, daysLeft);

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s14,
          vertical: AppSpacing.s12,
        ),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: texts.body.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    body,
                    style: texts.label.copyWith(
                      color: colors.inkSoft,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            AppButton(
              label: action,
              onPressed: onAction,
              disabledReason: disabledReason,
              showDisabledReason: false,
              size: AppButtonSize.medium,
              expand: false,
              variant: primaryAction
                  ? AppButtonVariant.primary
                  : AppButtonVariant.outlined,
            ),
          ],
        ),
      ),
    );
  }

  /// Title, explanation and action, from the canvas. Literal keys so the
  /// localization test can see them.
  static (String, String, String) _copy(
    BranchStatusKind kind,
    String? daysLeft,
  ) => switch (kind) {
    BranchStatusKind.changes => (
      'publish_changes_title'.tr(),
      'publish_changes_body'.tr(),
      'publish_changes_action'.tr(),
    ),
    BranchStatusKind.review => (
      'publish_review_title'.tr(),
      'publish_review_body'.tr(),
      'publish_review_action'.tr(),
    ),
    BranchStatusKind.approved => (
      'publish_approved_title'.tr(),
      'publish_approved_body'.tr(),
      'publish_approved_action'.tr(),
    ),
    BranchStatusKind.rejected => (
      'publish_rejected_title'.tr(),
      'publish_rejected_body'.tr(),
      'publish_rejected_action'.tr(),
    ),
    BranchStatusKind.draft => (
      'publish_draft_title'.tr(),
      'publish_draft_body'.tr(),
      'publish_draft_action'.tr(),
    ),
    BranchStatusKind.frozen => (
      'publish_frozen_title'.tr(),
      'publish_frozen_body'.tr(),
      'publish_frozen_action'.tr(),
    ),
    BranchStatusKind.unfreezePending => (
      'publish_unfreeze_pending_title'.tr(),
      'publish_unfreeze_pending_body'.tr(),
      'publish_unfreeze_pending_action'.tr(),
    ),
    BranchStatusKind.unfreezeRejected => (
      'publish_unfreeze_rejected_title'.tr(),
      'publish_unfreeze_rejected_body'.tr(),
      'publish_unfreeze_rejected_action'.tr(),
    ),
    BranchStatusKind.deletePending => (
      'publish_delete_pending_title'.tr(),
      'publish_delete_pending_body'.tr(),
      'publish_delete_pending_action'.tr(),
    ),
    BranchStatusKind.deleteApproved => (
      'publish_delete_approved_title'.tr(),
      'publish_delete_approved_body'.tr(),
      'publish_delete_approved_action'.tr(),
    ),
    BranchStatusKind.deleted => (
      'publish_deleted_title'.tr(),
      'publish_deleted_body'.tr(namedArgs: {'days': daysLeft ?? ''}),
      'publish_deleted_action'.tr(),
    ),
    BranchStatusKind.restorePending => (
      'publish_deleted_title'.tr(),
      'publish_restore_pending_body'.tr(),
      'publish_restore_pending_action'.tr(),
    ),
    BranchStatusKind.restoreRejected => (
      'publish_deleted_title'.tr(),
      'publish_restore_rejected_body'.tr(),
      'publish_restore_rejected_action'.tr(),
    ),
  };
}
