import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';

final class NewBranchState extends Equatable {
  const NewBranchState({this.branchId, this.catalogue});

  final String? branchId;

  /// The branch's specialities and doctors, once read.
  final Catalogue? catalogue;

  @override
  List<Object?> get props => [branchId, catalogue];
}

/// The new branch's specialities, doctors and times, which its steps
/// count (R37). The data form is the profile cubit's.
class NewBranchCubit extends Cubit<NewBranchState> {
  NewBranchCubit(this._catalogue) : super(const NewBranchState());

  final CatalogueRepository _catalogue;

  Future<void> load(String branchId) async {
    if (branchId != state.branchId) emit(NewBranchState(branchId: branchId));
    final result = await _catalogue.catalogue(branchId);
    if (isClosed || state.branchId != branchId) return;
    if (result case Ok(:final value)) {
      emit(NewBranchState(branchId: branchId, catalogue: value));
    }
  }
}
