import 'package:equatable/equatable.dart';

/// A name kept in both app languages; the header shows the one that
/// matches the app language (canvas «[اسم العيادة] – [اسم الفرع]»).
final class LocalizedName extends Equatable {
  const LocalizedName({required this.ar, required this.en});

  final String ar;
  final String en;

  String of(String languageCode) => languageCode == 'ar' ? ar : en;

  @override
  List<Object?> get props => [ar, en];
}

/// Where a branch stands with the admin (KB branch lifecycle).
enum BranchLifecycle {
  /// New, not sent for review yet.
  draft,
  review,
  approved,
  rejected,

  /// Visible to patients.
  published,
  frozen,

  /// Deleted, still inside the restore window.
  deleted,
}

enum BranchReviewStatus { draft, pending, approved, rejected }

enum BranchSubmission { publish, review }

/// A request to the admin that changes how the branch's bar reads.
enum BranchRequest {
  none,
  unfreezePending,
  unfreezeRejected,
  deletePending,
  deleteApproved,
  deleteRejected,
  restorePending,
  restoreRejected,
}

/// Where the clinic's request to freeze the branch stands (R44). Tracked
/// apart from [BranchRequest]: a freeze and a delete can both be open
/// (R52, canvas SettingsRejected). The branch works as usual until the
/// admin answers, so the status bar does not change.
enum FreezeRequest { none, pending, rejected }

/// What the admin's approval of a delete leaves to do (R41): the visits
/// booked before it run to the last one, then the branch goes.
final class DeleteApproval extends Equatable {
  const DeleteApproval({required this.remaining, required this.last});

  /// Visits still to come.
  final int remaining;

  /// The last of them.
  final DateTime last;

  @override
  List<Object?> get props => [remaining, last];
}

final class Branch extends Equatable {
  const Branch({
    required this.id,
    required this.name,
    required this.lifecycle,
    this.reviewStatus,
    this.request = BranchRequest.none,
    this.hasChanges = false,
    this.restoreDaysLeft,
    this.emergencyOn = false,
    this.emergencyLive = false,
    this.requestedOn,
    this.approval,
    this.freeze = FreezeRequest.none,
    this.freezeRequestedOn,
    this.version,
  });

  final String id;
  final LocalizedName name;
  final BranchLifecycle lifecycle;
  final BranchReviewStatus? reviewStatus;
  final BranchRequest request;

  /// Saved edits that patients don't see until "Publish".
  final bool hasChanges;

  /// Days left to ask for a restore ([BranchLifecycle.deleted] only).
  final int? restoreDaysLeft;

  /// «طوارئ ٢٤/٧» as the clinic saved it: a draft until "Update and
  /// publish" (R57, R71).
  final bool emergencyOn;

  /// «طوارئ ٢٤/٧» as patients see it now.
  final bool emergencyLive;

  /// The day the clinic sent the open or refused [request], as «أرسلتوا
  /// الطلب الأحد ١ نوفمبر» says it.
  final DateTime? requestedOn;

  /// Set while [request] is [BranchRequest.deleteApproved].
  final DeleteApproval? approval;

  final FreezeRequest freeze;

  /// The day the clinic sent the open or refused freeze request.
  final DateTime? freezeRequestedOn;

  /// The server's opaque revision, sent back with every change.
  final String? version;

  bool get isDeleted => lifecycle == BranchLifecycle.deleted;

  /// The next action permitted by the branch's review status.
  BranchSubmission? get submission => switch (reviewStatus) {
    null || BranchReviewStatus.approved => BranchSubmission.publish,
    BranchReviewStatus.draft ||
    BranchReviewStatus.rejected => BranchSubmission.review,
    BranchReviewStatus.pending => null,
  };

  /// The emergency switch was changed and not published yet.
  bool get emergencyPending => emergencyOn != emergencyLive;

  Branch copyWith({
    LocalizedName? name,
    BranchLifecycle? lifecycle,
    BranchReviewStatus? reviewStatus,
    BranchRequest? request,
    bool? hasChanges,
    bool? emergencyOn,
    bool? emergencyLive,
    DateTime? requestedOn,
    DeleteApproval? approval,
    FreezeRequest? freeze,
    DateTime? freezeRequestedOn,
    String? version,
  }) => Branch(
    id: id,
    name: name ?? this.name,
    lifecycle: lifecycle ?? this.lifecycle,
    reviewStatus: reviewStatus ?? this.reviewStatus,
    request: request ?? this.request,
    hasChanges: hasChanges ?? this.hasChanges,
    restoreDaysLeft: restoreDaysLeft,
    emergencyOn: emergencyOn ?? this.emergencyOn,
    emergencyLive: emergencyLive ?? this.emergencyLive,
    // A new request starts without the last one's day or approval.
    requestedOn: request == null ? this.requestedOn : requestedOn,
    approval: request == null ? this.approval : approval,
    freeze: freeze ?? this.freeze,
    freezeRequestedOn: freeze == null
        ? this.freezeRequestedOn
        : freezeRequestedOn,
    version: version ?? this.version,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    lifecycle,
    reviewStatus,
    request,
    hasChanges,
    restoreDaysLeft,
    emergencyOn,
    emergencyLive,
    requestedOn,
    approval,
    freeze,
    freezeRequestedOn,
    version,
  ];
}

/// The signed-in clinic and its branches.
final class ClinicBranches extends Equatable {
  const ClinicBranches({
    required this.clinicName,
    required this.branches,
    this.version,
  });

  final LocalizedName clinicName;
  final List<Branch> branches;

  /// The account's opaque revision, sent back when the name changes.
  final String? version;

  /// Renamed (R35): every branch that is not deleted has the new name to
  /// publish, as the server marks it.
  ClinicBranches renamed(LocalizedName name, {String? version}) =>
      ClinicBranches(
        clinicName: name,
        version: version ?? this.version,
        branches: List.unmodifiable([
          for (final b in branches)
            b.isDeleted ? b : b.copyWith(hasChanges: true),
        ]),
      );

  /// The same clinic with [branch] in place of the one with its id.
  ClinicBranches replace(Branch branch) => ClinicBranches(
    clinicName: clinicName,
    version: version,
    branches: List.unmodifiable([
      for (final b in branches) b.id == branch.id ? branch : b,
    ]),
  );

  @override
  List<Object?> get props => [clinicName, branches, version];
}
