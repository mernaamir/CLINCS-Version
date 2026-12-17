import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/domain/repositories/branch_repository.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_state.dart';

/// The selected branch, shared by the header, the tabs and every page
/// (registered as a singleton). Appointments, notifications and publishing
/// all follow it (canvas BranchPicker).
///
/// ASSUMPTION(design): the choice lives in memory and starts on the first
/// branch that is not deleted (STATUS D-016).
class BranchCubit extends Cubit<BranchState> {
  BranchCubit(this._repository) : super(const BranchState());

  final BranchRepository _repository;
  int _loadRevision = 0;

  Future<void> load() async {
    final revision = ++_loadRevision;
    emit(state.copyWith(status: LoadStatus.loading));
    final result = await _repository.load();
    if (isClosed || revision != _loadRevision) return;
    switch (result) {
      case Ok(:final value):
        final branches = _ordered(value.branches);
        final kept = branches.any((b) => b.id == state.selectedId);
        emit(
          BranchState(
            status: LoadStatus.ready,
            clinicName: value.clinicName,
            branches: branches,
            selectedId: kept
                ? state.selectedId
                : branches.isEmpty
                ? null
                : branches.first.id,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  void select(String branchId) {
    if (branchId == state.selectedId) return;
    emit(state.copyWith(selectedId: branchId));
  }

  /// A catalogue edit (doctors, times, leave) was saved as a draft: the
  /// selected branch now has changes patients don't see (R71).
  ///
  /// ASSUMPTION(api): the server reports this with the branch; until the
  /// contract exists the app marks it itself (STATUS D-043).
  /// The selected branch was edited; a saved profile also gives it its
  /// [name], as the profile owns the branch's name (clinic-v1.yaml).
  void markChanged({LocalizedName? name}) {
    final id = state.selectedId;
    if (id == null) return;
    emit(
      state.copyWith(
        branches: [
          for (final b in state.branches)
            b.id == id ? b.copyWith(hasChanges: true, name: name) : b,
        ],
      ),
    );
  }

  /// Back to the start, for the next account (sign out).
  void reset() {
    _loadRevision++;
    emit(const BranchState());
  }

  Future<Failure?> publish() =>
      _send(_repository.publish, waitForRefresh: true);

  Future<Failure?> requestUnfreeze() => _send(_repository.requestUnfreeze);

  Future<Failure?> cancelUnfreeze() => _send(_repository.cancelUnfreeze);

  Future<Failure?> requestRestore() => _send(_repository.requestRestore);

  Future<Failure?> cancelRestore() => _send(_repository.cancelRestore);

  /// Settings (R41, R44): requests the clinic sends and takes back for the
  /// selected branch.
  Future<Failure?> requestFreeze() => _send(_repository.requestFreeze);

  Future<Failure?> cancelFreeze() => _send(_repository.cancelFreeze);

  Future<Failure?> requestDelete() => _send(_repository.requestDelete);

  Future<Failure?> cancelDelete() => _send(_repository.cancelDelete);

  /// «إرسال للمراجعة» for the selected new branch (R37).
  Future<Failure?> sendForReview() =>
      _send(_repository.sendForReview, waitForRefresh: true);

  /// «حفظ اسم العيادة» (R35): the header and the picker show it at once,
  /// and every branch has it to publish.
  Future<Failure?> renameClinic(LocalizedName name) async {
    switch (await _repository.renameClinic(name)) {
      case Ok(:final value):
        _show(value);
        return null;
      case Err(:final failure):
        return _failed(failure);
    }
  }

  /// Remembers the id as soon as creation succeeds, then selects the draft
  /// using the fresh branch list. A failed reload can resume with that id.
  Future<Result<Branch>> createBranch(
    BranchProfile profile, {
    String? createdId,
    void Function(String id)? onCreated,
  }) async {
    final revision = _loadRevision;
    var id = createdId;
    if (id == null) {
      switch (await _repository.createBranch(profile)) {
        case Ok(:final value):
          id = value;
          onCreated?.call(value);
        case Err(:final failure):
          return Err(failure);
      }
    }
    if (isClosed || revision != _loadRevision) {
      return const Err(UnauthorizedFailure());
    }
    final result = await _repository.load();
    if (isClosed || revision != _loadRevision) {
      return const Err(UnauthorizedFailure());
    }
    switch (result) {
      case Ok(:final value):
        final branch = value.branches.where((b) => b.id == id).firstOrNull;
        if (branch == null) return const Err(NotFoundFailure());
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            clinicName: value.clinicName,
            branches: _ordered(value.branches),
            selectedId: branch.id,
          ),
        );
        return Ok(branch);
      case Err(:final failure):
        return Err(failure);
    }
  }

  /// «طوارئ ٢٤/٧» for the selected branch, saved as a draft (R57).
  Future<Failure?> setEmergency({required bool on}) =>
      _send((id) => _repository.setEmergency(id, on: on));

  /// Sends one request for the selected branch. Returns the failure, or
  /// null when it went through, so the page can show the right toast.
  Future<Failure?> _send(
    Future<Result<Branch>> Function(String branchId) request, {
    bool waitForRefresh = false,
  }) async {
    final id = state.selectedId;
    if (id == null || state.busy) return null;
    final revision = _loadRevision;
    emit(state.copyWith(busy: true));
    final result = await request(id);
    if (isClosed || revision != _loadRevision) {
      return const UnauthorizedFailure();
    }
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            busy: false,
            branches: [
              for (final b in state.branches) b.id == value.id ? value : b,
            ],
          ),
        );
        return null;
      case Err(:final failure):
        if (waitForRefresh && failure is ConflictFailure) {
          await _refresh();
          if (isClosed || revision != _loadRevision) {
            return const UnauthorizedFailure();
          }
          emit(state.copyWith(busy: false));
          return failure;
        }
        emit(state.copyWith(busy: false));
        return _failed(failure);
    }
  }

  /// A conflict means what is shown is out of date: the branches reload
  /// behind the failure's message, the selection kept.
  Failure _failed(Failure failure) {
    if (failure is ConflictFailure) _refresh().ignore();
    return failure;
  }

  Future<void> _refresh() async {
    final revision = _loadRevision;
    final result = await _repository.load();
    if (isClosed || revision != _loadRevision) return;
    if (result case Ok(:final value)) _show(value);
  }

  /// The clinic as the server now has it, the selection kept.
  void _show(ClinicBranches clinic) => emit(
    state.copyWith(
      clinicName: clinic.clinicName,
      branches: _ordered(clinic.branches),
    ),
  );

  /// Deleted branches go last (canvas BranchPicker).
  static List<Branch> _ordered(List<Branch> branches) => [
    ...branches.where((b) => !b.isDeleted),
    ...branches.where((b) => b.isDeleted),
  ];
}
