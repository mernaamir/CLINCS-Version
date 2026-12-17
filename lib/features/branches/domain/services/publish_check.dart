/// The failure code of a publish or a review refused for what the branch
/// lacks; its field codes name the missing items.
const branchIncompleteCode = 'branch_incomplete';

/// The current branch is already with the administration for review.
const branchReviewPendingCode = 'branch_review_pending';

/// The server's check before «نشر» / «حدّث وانشر» (R48, R53): what the
/// whole branch still lacks, field → codes; empty when it can publish.
///
/// ASSUMPTION(api): the server answers a publish of an incomplete branch
/// with 422 `branch_incomplete` and these codes (docs/api/profile.md).
/// Only the mock asks it directly.
abstract interface class PublishCheck {
  ///
  /// [requireHours] is false for «إرسال للمراجعة» of a new branch, whose
  /// hours are completed from «ملف العيادة» (canvas NewBranch); publishing
  /// asks for them (R53).
  Future<Map<String, List<String>>> gaps(
    String branchId, {
    bool requireHours = true,
  });
}
