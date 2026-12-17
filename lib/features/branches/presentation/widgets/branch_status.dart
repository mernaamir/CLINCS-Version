import 'package:easy_localization/easy_localization.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/publish_bar.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/l10n/failure_l10n.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/domain/services/publish_check.dart';

String submissionFailureMessage(Failure failure) => switch (failure) {
  ConflictFailure(code: branchReviewPendingCode) => 'publish_review_title'.tr(),
  ConflictFailure(code: 'stale') ||
  ConflictFailure(serverMessage: 'stale') => 'publish_stale'.tr(),
  _ => failure.localizedMessage,
};

String submissionSuccessMessage(Branch? branch) =>
    branch?.lifecycle == BranchLifecycle.published
    ? 'publish_done'.tr()
    : 'newbranch_sent'.tr();

/// The status bar a branch shows under the header, or null when it is
/// published with nothing waiting (plan §8 order, [PublishBar.pick]).
BranchStatusKind? statusBarKind(Branch branch) => PublishBar.pick([
  ?switch (branch.lifecycle) {
    BranchLifecycle.draft => BranchStatusKind.draft,
    BranchLifecycle.review => BranchStatusKind.review,
    BranchLifecycle.approved => BranchStatusKind.approved,
    BranchLifecycle.rejected => BranchStatusKind.rejected,
    BranchLifecycle.frozen => BranchStatusKind.frozen,
    BranchLifecycle.deleted => BranchStatusKind.deleted,
    BranchLifecycle.published => null,
  },
  ?switch (branch.request) {
    // Settings shows a refused delete; the bar stays as the branch's state.
    BranchRequest.none || BranchRequest.deleteRejected => null,
    BranchRequest.unfreezePending => BranchStatusKind.unfreezePending,
    BranchRequest.unfreezeRejected => BranchStatusKind.unfreezeRejected,
    BranchRequest.deletePending => BranchStatusKind.deletePending,
    BranchRequest.deleteApproved => BranchStatusKind.deleteApproved,
    BranchRequest.restorePending => BranchStatusKind.restorePending,
    BranchRequest.restoreRejected => BranchStatusKind.restoreRejected,
  },
]);

/// Saved changes show their own bar under the status bar, only while the
/// branch is published or frozen (plan §8).
bool showsChangesBar(Branch branch) =>
    branch.hasChanges &&
    (branch.lifecycle == BranchLifecycle.published ||
        branch.lifecycle == BranchLifecycle.frozen);

/// "[clinic] – [branch]" in the app language (canvas AppHeader).
String branchLabel(LocalizedName clinic, Branch branch, String languageCode) =>
    'header_branch_label'.tr(
      namedArgs: {
        'clinic': clinic.of(languageCode),
        'branch': branch.name.of(languageCode),
      },
    );

/// The line under a branch in the picker (canvas BranchPicker).
String branchStatusLine(Branch branch, int unread, AppFormat format) =>
    switch (branch.lifecycle) {
      BranchLifecycle.published =>
        unread > 0
            ? 'branch_status_published_unread'.tr(
                namedArgs: {'count': format.number(unread)},
              )
            : 'branch_status_published'.tr(),
      BranchLifecycle.review => 'branch_status_review'.tr(),
      BranchLifecycle.approved => 'branch_status_approved'.tr(),
      BranchLifecycle.rejected => 'branch_status_rejected'.tr(),
      BranchLifecycle.draft => 'branch_status_draft'.tr(),
      BranchLifecycle.frozen => switch (branch.request) {
        BranchRequest.unfreezePending => 'branch_status_unfreeze_pending'.tr(),
        BranchRequest.unfreezeRejected =>
          'branch_status_unfreeze_rejected'.tr(),
        _ => 'branch_status_frozen'.tr(),
      },
      BranchLifecycle.deleted => 'branch_status_deleted'.tr(
        namedArgs: {'days': format.number(branch.restoreDaysLeft ?? 0)},
      ),
    };
