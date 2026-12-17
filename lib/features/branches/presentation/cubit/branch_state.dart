import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';

final class BranchState extends Equatable {
  const BranchState({
    this.status = LoadStatus.loading,
    this.clinicName,
    this.branches = const [],
    this.selectedId,
    this.busy = false,
    this.failure,
  });

  final LoadStatus status;
  final LocalizedName? clinicName;

  /// Deleted branches last (canvas BranchPicker).
  final List<Branch> branches;
  final String? selectedId;

  /// A status-bar request is on its way; its button shows the spinner.
  final bool busy;
  final Failure? failure;

  Branch? get selected {
    for (final branch in branches) {
      if (branch.id == selectedId) return branch;
    }
    return null;
  }

  BranchState copyWith({
    LoadStatus? status,
    LocalizedName? clinicName,
    List<Branch>? branches,
    String? selectedId,
    bool? busy,
    Failure? failure,
  }) => BranchState(
    status: status ?? this.status,
    clinicName: clinicName ?? this.clinicName,
    branches: branches ?? this.branches,
    selectedId: selectedId ?? this.selectedId,
    busy: busy ?? this.busy,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    clinicName,
    branches,
    selectedId,
    busy,
    failure,
  ];
}
