import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';

final class DoctorsState extends Equatable {
  const DoctorsState({
    this.status = LoadStatus.loading,
    this.branchId,
    this.catalogue = const Catalogue(),
    this.expanded = const {},
    this.failure,
    this.revision = 0,
    this.drafts = 0,
  });

  final LoadStatus status;
  final String? branchId;
  final Catalogue catalogue;

  /// The specialities shown open (canvas Doctors: expand and collapse).
  final Set<String> expanded;
  final Failure? failure;

  /// Goes up after any saved change, so Schedule and the other views
  /// reload the branch's doctors and bookings.
  final int revision;

  /// Goes up after an addition or an edit, which waits for «حدّث وانشر»;
  /// removals are immediate and leave it as it is (canvas Doctors).
  final int drafts;

  bool get isEmpty => catalogue.specialities.isEmpty;

  DoctorsState copyWith({
    LoadStatus? status,
    Catalogue? catalogue,
    Set<String>? expanded,
    Failure? failure,
    int? revision,
    int? drafts,
  }) => DoctorsState(
    status: status ?? this.status,
    branchId: branchId,
    catalogue: catalogue ?? this.catalogue,
    expanded: expanded ?? this.expanded,
    failure: failure ?? this.failure,
    revision: revision ?? this.revision,
    drafts: drafts ?? this.drafts,
  );

  @override
  List<Object?> get props => [
    status,
    branchId,
    catalogue,
    expanded,
    failure,
    revision,
    drafts,
  ];
}
