import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';

final class OffersState extends Equatable {
  const OffersState({
    this.status = LoadStatus.loading,
    this.branchId,
    this.offers = const [],
    this.catalogue = const Catalogue(),
    this.busyId,
    this.failure,
    this.drafts = 0,
  });

  final LoadStatus status;
  final String? branchId;
  final List<Offer> offers;

  /// The branch's specialities and services, for the offers' names (R32).
  final Catalogue catalogue;

  /// The offer being paused, resumed or deleted.
  final String? busyId;
  final Failure? failure;

  /// Goes up after each change: they all wait for «حدّث وانشر» (R31).
  final int drafts;

  OffersState copyWith({
    LoadStatus? status,
    List<Offer>? offers,
    Catalogue? catalogue,
    String? busyId,
    bool clearBusy = false,
    Failure? failure,
    int? drafts,
  }) => OffersState(
    status: status ?? this.status,
    branchId: branchId,
    offers: offers ?? this.offers,
    catalogue: catalogue ?? this.catalogue,
    busyId: clearBusy ? null : busyId ?? this.busyId,
    failure: failure ?? this.failure,
    drafts: drafts ?? this.drafts,
  );

  @override
  List<Object?> get props => [
    status,
    branchId,
    offers,
    catalogue,
    busyId,
    failure,
    drafts,
  ];
}
