import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/patient_repository.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/cubit/patients_state.dart';

/// «المرضى» for the selected branch (R58): the people who booked through
/// the app, searched by name or phone. Reloads when the branch changes.
class PatientsCubit extends Cubit<PatientsState> {
  PatientsCubit(this._patients) : super(const PatientsState());

  final PatientRepository _patients;
  int _requestRevision = 0;

  Future<void> load(String? branchId, {bool fromServer = false}) async {
    if (branchId == null) {
      reset();
      return;
    }
    final same = branchId == state.branchId;
    emit(
      PatientsState(
        branchId: branchId,
        // Same branch again (retry): keep the list and the search.
        patients: same ? state.patients : const [],
        query: same ? state.query : '',
      ),
    );
    await _fetch(branchId, fromServer: fromServer);
  }

  Future<void> retry() => load(state.branchId, fromServer: true);

  /// Silent reload after a booking changed elsewhere.
  Future<void> refresh({bool fromServer = false}) async {
    final branchId = state.branchId;
    if (branchId == null || state.status != LoadStatus.ready) return;
    await _fetch(branchId, silent: true, fromServer: fromServer);
  }

  void search(String query) => emit(state.copyWith(query: query));

  void reset() => showBranchState(LoadStatus.loading, null);

  void showBranchState(LoadStatus status, Failure? failure) {
    _requestRevision++;
    emit(PatientsState(status: status, failure: failure));
  }

  Future<void> _fetch(
    String branchId, {
    required bool fromServer,
    bool silent = false,
  }) async {
    final revision = ++_requestRevision;
    final result = await _patients.patients(branchId, refresh: fromServer);
    if (isClosed || revision != _requestRevision) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: LoadStatus.ready, patients: value));
      case Err(:final failure):
        if (!silent) {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
        }
    }
  }
}
