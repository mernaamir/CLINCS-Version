import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/profile_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/branches/data/datasources/branch_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/branches/data/models/branch_model.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/domain/services/publish_check.dart';

/// Mock branches from `assets/mock/branches.json`, one per canvas state.
/// Requests change the copy in memory, as the admin's answer would.
final class FakeBranchDataSource implements BranchRemoteDataSource {
  FakeBranchDataSource({
    AssetBundle? bundle,
    this.latency = const Duration(milliseconds: 600),
    PublishCheck? Function()? check,
    ProfileRemoteDataSource Function()? profiles,
    Clock clock = const KuwaitClock(),
  }) : _bundle = bundle ?? rootBundle,
       _check = check,
       _profiles = profiles,
       _clock = clock;

  static const asset = 'assets/mock/branches.json';

  final AssetBundle _bundle;
  final Duration latency;

  final Clock _clock;

  /// What the server checks before publishing (R48), read when asked.
  final PublishCheck? Function()? _check;
  final ProfileRemoteDataSource Function()? _profiles;

  ClinicBranches? _clinic;

  /// Branches with saved edits other than the emergency switch.
  final Set<String> _edits = {};

  Future<ClinicBranches> _load() async {
    final loaded = _clinic;
    if (loaded != null) return loaded;
    final clinic = BranchModel.clinicFromJson(
      jsonDecode(await _bundle.loadString(asset)) as Map<String, Object?>,
    );
    _edits.addAll(clinic.branches.where((b) => b.hasChanges).map((b) => b.id));
    return _clinic = clinic;
  }

  @override
  Future<ClinicBranches> load() async {
    final clinic = await _load();
    await Future<void>.delayed(latency);
    return clinic;
  }

  Future<Branch> _update(
    String branchId,
    Branch Function(Branch branch) change,
  ) async {
    final clinic = await _load();
    await Future<void>.delayed(latency);
    final index = clinic.branches.indexWhere((b) => b.id == branchId);
    if (index < 0) {
      throw const ApiException(statusCode: 404, code: 'branch_not_found');
    }
    final updated = change(clinic.branches[index]);
    _clinic = ClinicBranches(
      clinicName: clinic.clinicName,
      branches: [...clinic.branches]..[index] = updated,
    );
    return updated;
  }

  @override
  Future<Branch> publish(String branchId) async {
    final gaps = await _check?.call()?.gaps(branchId) ?? const {};
    if (gaps.isNotEmpty) {
      await Future<void>.delayed(latency);
      throw ApiException(
        statusCode: 422,
        code: branchIncompleteCode,
        fieldCodes: gaps,
      );
    }
    return _publish(branchId);
  }

  Future<Branch> _publish(String branchId) => _update(branchId, (b) {
    _edits.remove(branchId);
    return b.copyWith(
      lifecycle: BranchLifecycle.published,
      hasChanges: false,
      emergencyLive: b.emergencyOn,
    );
  });

  @override
  Future<Branch> setEmergency(String branchId, {required bool on}) => _update(
    branchId,
    (b) => b.copyWith(
      emergencyOn: on,
      // Switching back leaves only the other edits to publish.
      hasChanges: _edits.contains(branchId) || on != b.emergencyLive,
    ),
  );

  /// Which requests wait for the admin. ASSUMPTION(api): the freeze is
  /// tracked apart from the others (R52, docs/api/branches.md).
  static bool _open(BranchRequest r) => switch (r) {
    BranchRequest.unfreezePending ||
    BranchRequest.deletePending ||
    BranchRequest.deleteApproved ||
    BranchRequest.restorePending => true,
    _ => false,
  };

  static DateTime _day(Clock clock) {
    final now = clock.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  Future<Branch> requestFreeze(String branchId) => _update(branchId, (b) {
    if (b.freeze == FreezeRequest.pending) {
      throw const ApiException(statusCode: 409, code: 'request_pending');
    }
    if (b.lifecycle != BranchLifecycle.published) {
      throw const ApiException(statusCode: 409, code: 'branch_state');
    }
    return b.copyWith(
      freeze: FreezeRequest.pending,
      freezeRequestedOn: _day(_clock),
    );
  });

  @override
  Future<Branch> cancelFreeze(String branchId) =>
      _update(branchId, (b) => b.copyWith(freeze: FreezeRequest.none));

  @override
  Future<Branch> requestDelete(String branchId) => _update(branchId, (b) {
    if (_open(b.request)) {
      throw const ApiException(statusCode: 409, code: 'request_pending');
    }
    if (b.isDeleted) {
      throw const ApiException(statusCode: 409, code: 'branch_state');
    }
    return b.copyWith(
      request: BranchRequest.deletePending,
      requestedOn: _day(_clock),
    );
  });

  @override
  Future<Branch> cancelDelete(String branchId) =>
      _update(branchId, (b) => b.copyWith(request: BranchRequest.none));

  @override
  Future<ClinicBranches> renameClinic(LocalizedName name) async {
    final clinic = await _load();
    await Future<void>.delayed(latency);
    final open = clinic.branches.where((b) => !b.isDeleted).map((b) => b.id);
    _edits.addAll(open);
    return _clinic = clinic.renamed(name);
  }

  var _created = 0;

  @override
  Future<String> createBranch(BranchProfile profile) async {
    final clinic = await _load();
    await Future<void>.delayed(latency);
    final id = 'b-new-${++_created}';
    final saved = await _profiles?.call().save(
      id,
      profile.copyWith(hours: closedWeek, insurerIds: const {}),
      requireHours: false,
    );
    final branch = Branch(
      id: id,
      name: saved?.name ?? profile.name,
      lifecycle: BranchLifecycle.draft,
      reviewStatus: BranchReviewStatus.draft,
    );
    _clinic = ClinicBranches(
      clinicName: clinic.clinicName,
      branches: [...clinic.branches, branch],
    );
    return id;
  }

  @override
  Future<Branch> sendForReview(String branchId) async {
    final gaps =
        await _check?.call()?.gaps(branchId, requireHours: false) ?? const {};
    if (gaps.isNotEmpty) {
      await Future<void>.delayed(latency);
      throw ApiException(
        statusCode: 422,
        code: branchIncompleteCode,
        fieldCodes: gaps,
      );
    }
    return _update(
      branchId,
      (b) => b.copyWith(
        lifecycle: BranchLifecycle.review,
        reviewStatus: BranchReviewStatus.pending,
      ),
    );
  }

  /// The admin's answer, which only the admin gives: tests and the
  /// gallery use it to reach the states the app can't cause itself.
  Future<void> answer(
    String branchId, {
    BranchRequest? request,
    DateTime? requestedOn,
    DeleteApproval? approval,
    FreezeRequest? freeze,
    DateTime? freezeRequestedOn,
  }) => _update(
    branchId,
    (b) => b.copyWith(
      request: request,
      requestedOn: requestedOn,
      approval: approval,
      freeze: freeze,
      freezeRequestedOn: freezeRequestedOn,
    ),
  );

  @override
  Future<Branch> requestUnfreeze(String branchId) => _update(
    branchId,
    (b) => b.copyWith(request: BranchRequest.unfreezePending),
  );

  @override
  Future<Branch> cancelUnfreeze(String branchId) =>
      _update(branchId, (b) => b.copyWith(request: BranchRequest.none));

  @override
  Future<Branch> requestRestore(String branchId) => _update(
    branchId,
    (b) => b.copyWith(request: BranchRequest.restorePending),
  );

  @override
  Future<Branch> cancelRestore(String branchId) =>
      _update(branchId, (b) => b.copyWith(request: BranchRequest.none));
}
