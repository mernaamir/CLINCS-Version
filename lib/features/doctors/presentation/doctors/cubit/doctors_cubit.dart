import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_state.dart';

/// «التخصصات والأطباء» for the selected branch (R23, R25): specialities
/// with their services and doctors. Each action returns its `Failure`, or
/// null once saved, and reloads the catalogue.
class DoctorsCubit extends Cubit<DoctorsState> {
  DoctorsCubit(this._repository) : super(const DoctorsState());

  final CatalogueRepository _repository;

  Future<void> load(String? branchId) async {
    if (branchId == null) {
      emit(const DoctorsState());
      return;
    }
    final same = branchId == state.branchId;
    emit(
      DoctorsState(
        branchId: branchId,
        catalogue: same ? state.catalogue : const Catalogue(),
        expanded: same ? state.expanded : const {},
        revision: state.revision,
        drafts: state.drafts,
      ),
    );
    await _fetch(branchId);
  }

  Future<void> retry() => load(state.branchId);

  /// Silent reload after a change made elsewhere (a booking cancelled).
  Future<void> refresh() async {
    final branchId = state.branchId;
    if (branchId == null || state.status != LoadStatus.ready) return;
    await _fetch(branchId, silent: true);
  }

  /// The doctor form or the delete sheet saved something: reload and let
  /// the other views know.
  Future<void> changed({required bool draft}) async {
    _bump(draft: draft);
    await refresh();
  }

  void toggle(String specialityId) {
    final open = {...state.expanded};
    if (!open.remove(specialityId)) open.add(specialityId);
    emit(state.copyWith(expanded: open));
  }

  void reset() => emit(const DoctorsState());

  Future<Failure?> addSpeciality(LocalizedName name) async {
    final result = await _run((b) => _repository.addSpeciality(b, name));
    if (result case Ok(:final value)) {
      emit(state.copyWith(expanded: {...state.expanded, value.id}));
    }
    return _done(result, draft: true);
  }

  Future<Failure?> deleteSpeciality(String specialityId) async => _done(
    await _run((b) => _repository.deleteSpeciality(b, specialityId)),
    draft: false,
  );

  Future<Failure?> addService(String specialityId, LocalizedName name) async =>
      _done(
        await _run((b) => _repository.addService(b, specialityId, name)),
        draft: true,
      );

  Future<Failure?> deleteService(String specialityId, String serviceId) async =>
      _done(
        await _run(
          (b) => _repository.deleteService(b, specialityId, serviceId),
        ),
        draft: false,
      );

  Future<Failure?> link(String doctorId, Membership membership) async => _done(
    await _run((b) => _repository.link(b, doctorId, membership)),
    draft: true,
  );

  Future<Failure?> unlink(String doctorId, String specialityId) async => _done(
    await _run((b) => _repository.unlink(b, doctorId, specialityId)),
    draft: false,
  );

  Future<Result<T>> _run<T>(
    Future<Result<T>> Function(String branchId) request,
  ) async {
    final branchId = state.branchId;
    if (branchId == null) return const Err(UnknownFailure());
    return request(branchId);
  }

  Future<Failure?> _done(Result<Object?> result, {required bool draft}) async {
    switch (result) {
      case Ok():
        await changed(draft: draft);
        return null;
      case Err(:final failure):
        // Someone else may have changed the catalogue meanwhile.
        await refresh();
        return failure;
    }
  }

  void _bump({required bool draft}) => emit(
    state.copyWith(
      revision: state.revision + 1,
      drafts: draft ? state.drafts + 1 : state.drafts,
    ),
  );

  Future<void> _fetch(String branchId, {bool silent = false}) async {
    final result = await _repository.catalogue(branchId);
    if (isClosed || state.branchId != branchId) return;
    switch (result) {
      case Ok(:final value):
        final first =
            state.status == LoadStatus.loading &&
            state.expanded.isEmpty &&
            value.specialities.isNotEmpty;
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            catalogue: value,
            // The first speciality opens on the first load (canvas).
            expanded: first ? {value.specialities.first.id} : null,
          ),
        );
      case Err(:final failure):
        if (!silent) {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
        }
    }
  }
}
