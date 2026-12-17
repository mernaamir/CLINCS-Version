import 'package:dio/dio.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/network/clinic_api.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

/// Sends a change to one branch with the branch's revision (`updatedAt`),
/// as every branch write of `clinic-v1.yaml` asks, and keeps the revision
/// the server answers. A 409 means the snapshot is stale: the next load
/// asks the server again.
final class BranchWriter {
  const BranchWriter(this._api, this._workspace);

  final ClinicApi _api;
  final WorkspaceRemoteDataSource _workspace;

  /// Returns the server's answer, empty when it sends none.
  Future<Map<String, Object?>> send(
    String branchId,
    String path, {
    required String method,
    Map<String, Object?> data = const {},
    MultipartFile? image,
    bool multipart = false,
  }) => sendTo(
    branchId,
    (_) => path,
    method: method,
    data: data,
    image: image,
    multipart: multipart,
  );

  /// Selects the path and revision from the same branch snapshot.
  Future<Map<String, Object?>> sendTo(
    String branchId,
    String Function(Branch) pathFor, {
    required String method,
    Map<String, Object?> data = const {},
    MultipartFile? image,
    bool multipart = false,
  }) async {
    final credential = _workspace.credential;
    final branch = await _workspace.branch(branchId);
    if (!identical(credential, _workspace.credential)) {
      throw const ApiException(statusCode: 401);
    }
    final path = pathFor(branch);
    final fields = {...data, 'updatedAt': branch.version};
    final Map<String, Object?>? response;
    try {
      response = await _api.request<Map<String, Object?>>(
        path,
        method: method,
        data: multipart || image != null
            ? FormData.fromMap({...fields, 'image': ?image})
            : fields,
      );
    } on ApiException catch (error) {
      if (error.statusCode == 409 &&
          identical(credential, _workspace.credential)) {
        _workspace.invalidate();
      }
      rethrow;
    }
    if (!identical(credential, _workspace.credential)) {
      throw const ApiException(statusCode: 401);
    }
    if (response case {'updatedAt': final String version}) {
      _workspace.recordBranchWrite(branch, version);
    }
    return response ?? const {};
  }
}
