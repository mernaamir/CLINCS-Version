import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/network/api_session.dart';
import 'package:urclinic_clinic_app/core/network/clinic_api.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/data/models/profile_model.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/branches/data/datasources/branch_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/branches/data/models/branch_model.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/domain/services/publish_check.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

/// The branches from the `/bootstrap` snapshot, and the changes the clinic
/// makes to them (docs/api/branches.md). Each change is written back to the
/// snapshot, so every view sees it.
///
/// Status requests are shown as sent until the next load.
final class ApiBranchDataSource implements BranchRemoteDataSource {
  ApiBranchDataSource(this._api, this._workspace, this._writer, this._clock);

  final ClinicApi _api;
  final WorkspaceRemoteDataSource _workspace;
  final BranchWriter _writer;
  final Clock _clock;
  ApiCredential? _submissionSession;
  final _awaitingRefresh = <String>{};

  @override
  Future<ClinicBranches> load() async =>
      (await _workspace.load(refresh: true)).clinic;

  @override
  Future<Branch> setEmergency(String branchId, {required bool on}) => _change(
    branchId,
    () => _writer.send(
      branchId,
      '/branches/$branchId/emergency',
      method: 'PUT',
      data: {'on': on},
    ),
    // ASSUMPTION(api): Q-29, a saved switch is a change to publish.
    (branch) => branch.copyWith(emergencyOn: on, hasChanges: true),
  );

  @override
  Future<Branch> publish(String branchId) => _submit(branchId);

  @override
  Future<Branch> sendForReview(String branchId) => _submit(branchId);

  @override
  Future<Branch> requestFreeze(String branchId) => _request(
    branchId,
    'freeze',
    open: true,
    (branch) => branch.copyWith(
      freeze: FreezeRequest.pending,
      freezeRequestedOn: _today(),
    ),
  );

  @override
  Future<Branch> cancelFreeze(String branchId) => _request(
    branchId,
    'freeze',
    open: false,
    (branch) => branch.copyWith(freeze: FreezeRequest.none),
  );

  @override
  Future<Branch> requestUnfreeze(String branchId) =>
      _open(branchId, 'unfreeze', BranchRequest.unfreezePending);

  @override
  Future<Branch> cancelUnfreeze(String branchId) =>
      _withdraw(branchId, 'unfreeze');

  @override
  Future<Branch> requestDelete(String branchId) =>
      _open(branchId, 'delete', BranchRequest.deletePending);

  @override
  Future<Branch> cancelDelete(String branchId) => _withdraw(branchId, 'delete');

  @override
  Future<Branch> requestRestore(String branchId) =>
      _open(branchId, 'restore', BranchRequest.restorePending);

  @override
  Future<Branch> cancelRestore(String branchId) =>
      _withdraw(branchId, 'restore');

  @override
  Future<ClinicBranches> renameClinic(LocalizedName name) async {
    final clinic = (await _workspace.load()).clinic;
    final Map<String, Object?>? response;
    try {
      response = await _api.request<Map<String, Object?>>(
        '/account/name',
        method: 'PUT',
        data: {
          'updatedAt': clinic.version,
          'name': {'ar': name.ar, 'en': name.en},
        },
      );
    } on ApiException catch (error) {
      if (error.statusCode == 409) _workspace.invalidate();
      rethrow;
    }
    final renamed = switch (response) {
      {'name': final Object? saved, 'updatedAt': final String version} =>
        clinic.renamed(BranchModel.bilingual(saved), version: version),
      _ => throw const FormatException('Invalid account response'),
    };
    _workspace.replaceClinic(renamed);
    return renamed;
  }

  @override
  Future<String> createBranch(BranchProfile profile) async {
    final response = await _api.request<Map<String, Object?>>(
      '/branches',
      method: 'POST',
      // Q-17: hours and departments are filled in after the initial save.
      data: {
        'profile': ProfileModel.toApi(
          ProfileModel.trimmed(profile).copyWith(hours: closedWeek),
          const [],
        ),
      },
    );
    if (response case {'id': final int id}) {
      _workspace.invalidate();
      return id.toString();
    }
    throw const FormatException('Branch creation response is missing its id');
  }

  /// «نشر» or «إرسال للمراجعة». The answer says what is missing, or
  /// carries no revision: the snapshot is read again.
  Future<Branch> _submit(String branchId) async {
    final credential = _workspace.credential;
    if (credential == null) throw const ApiException(statusCode: 401);
    if (!identical(_submissionSession, credential)) {
      _submissionSession = credential;
      _awaitingRefresh.clear();
    }
    if (!_awaitingRefresh.contains(branchId)) {
      final answer = await _writer.sendTo(branchId, (branch) {
        final action = branch.submission;
        if (action == null) {
          throw const ApiException(
            statusCode: 409,
            code: branchReviewPendingCode,
          );
        }
        return '/branches/$branchId/${action.name}';
      }, method: 'POST');
      if (!identical(credential, _workspace.credential)) {
        throw const ApiException(statusCode: 401);
      }
      if (answer['ok'] != true) {
        throw ApiException(
          statusCode: 422,
          code: branchIncompleteCode,
          fieldCodes: _missing(answer),
        );
      }
      _awaitingRefresh.add(branchId);
    }
    // Q-22: a successful POST is followed by a read. Retry the read if it fails.
    _workspace.invalidate();
    final branch = await _workspace.branch(branchId);
    if (!identical(credential, _workspace.credential)) {
      throw const ApiException(statusCode: 401);
    }
    _awaitingRefresh.remove(branchId);
    return branch;
  }

  Future<Branch> _open(String branchId, String type, BranchRequest request) =>
      _request(
        branchId,
        type,
        open: true,
        (branch) => branch.copyWith(request: request, requestedOn: _today()),
      );

  Future<Branch> _withdraw(String branchId, String type) => _request(
    branchId,
    type,
    open: false,
    (branch) => branch.copyWith(request: BranchRequest.none),
  );

  /// Sends or withdraws a status request for the admin (R41, R44, R52).
  Future<Branch> _request(
    String branchId,
    String type,
    Branch Function(Branch) sent, {
    required bool open,
  }) => _change(
    branchId,
    () => _writer.send(
      branchId,
      '/branches/$branchId/requests/$type',
      method: open ? 'POST' : 'DELETE',
    ),
    sent,
  );

  Future<Branch> _change(
    String branchId,
    Future<void> Function() send,
    Branch Function(Branch) sent,
  ) async {
    await send();
    return _apply(branchId, sent);
  }

  /// The branch as sent, in the snapshot and returned.
  Future<Branch> _apply(String branchId, Branch Function(Branch) sent) async {
    final updated = sent(await _workspace.branch(branchId));
    _workspace.replaceBranch(updated);
    return updated;
  }

  DateTime _today() => dateOnly(_clock.now());

  /// What the server names as missing, as the app's field codes. The
  /// profile's own fields are checked by the app itself.
  // ASSUMPTION(api): Q-21, `branch` names no field and a doctor's id is
  // not listed.
  static Map<String, List<String>> _missing(Map<String, Object?> answer) => {
    if (answer['logo'] == true) ProfileField.logo: const [ProfileGap.required],
    if (answer['specialities'] == true)
      ProfileField.specialities: const [ProfileGap.required],
    if (answer['doctors'] case [_, ...])
      ProfileField.doctors: const [ProfileGap.required],
  };
}
