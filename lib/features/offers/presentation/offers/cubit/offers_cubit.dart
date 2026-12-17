import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/domain/repositories/offer_repository.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_state.dart';

/// «العروض» for the selected branch (R31): pause, resume and delete wait
/// for «حدّث وانشر» like additions and edits.
class OffersCubit extends Cubit<OffersState> {
  OffersCubit(this._offers, this._catalogue, this._clock)
    : super(const OffersState());

  final OfferRepository _offers;
  final CatalogueRepository _catalogue;
  final Clock _clock;
  var _selection = 0;
  var _read = 0;

  DateTime get today => dateOnly(_clock.now());

  Future<void> load(String? branchId, {bool refresh = false}) async {
    _selection++;
    if (branchId == null) {
      emit(const OffersState());
      return;
    }
    emit(OffersState(branchId: branchId, drafts: state.drafts));
    await _fetch(branchId, refresh: refresh);
  }

  Future<void> retry() => load(state.branchId, refresh: true);

  void reset() {
    _selection++;
    emit(const OffersState());
  }

  void showBranchState(LoadStatus status, Failure? failure) {
    if (state.branchId != null) return;
    emit(state.copyWith(status: status, failure: failure));
  }

  Future<void> open() async {
    final branchId = state.branchId;
    if (branchId == null || state.busyId != null) return;
    await load(branchId, refresh: true);
  }

  /// Silent reload: the catalogue or an offer changed elsewhere.
  Future<void> refresh() async {
    final branchId = state.branchId;
    if (branchId == null || state.status != LoadStatus.ready) return;
    await _fetch(branchId, silent: true);
  }

  /// The form saved an offer.
  Future<void> saved({String? branchId}) async {
    if (isClosed || (branchId != null && state.branchId != branchId)) return;
    emit(state.copyWith(drafts: state.drafts + 1));
    await refresh();
  }

  Future<Failure?> setPaused(Offer offer, {required bool paused}) =>
      _act(offer.id, (b) => _offers.setPaused(b, offer.id, paused: paused));

  Future<Failure?> delete(Offer offer) =>
      _act(offer.id, (b) => _offers.delete(b, offer.id));

  Future<Failure?> _act(
    String offerId,
    Future<Result<Object?>> Function(String branchId) request,
  ) async {
    final branchId = state.branchId;
    if (branchId == null || state.busyId != null) {
      return const ConflictFailure();
    }
    final selection = _selection;
    emit(state.copyWith(busyId: offerId));
    final result = await request(branchId);
    if (isClosed || _selection != selection) return const ConflictFailure();
    if (result case Ok()) {
      await saved(branchId: branchId);
    } else {
      await refresh();
    }
    if (!isClosed && _selection == selection) {
      emit(state.copyWith(clearBusy: true));
    }
    return switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
  }

  Future<void> _fetch(
    String branchId, {
    bool silent = false,
    bool refresh = false,
  }) async {
    final selection = _selection;
    final read = ++_read;
    final (offers, catalogue) = await (
      _offers.offers(branchId, refresh: refresh),
      _catalogue.catalogue(branchId),
    ).wait;
    if (isClosed || _selection != selection || _read != read) return;
    switch ((offers, catalogue)) {
      case (Ok(value: final o), Ok(value: final c)):
        emit(state.copyWith(status: LoadStatus.ready, offers: o, catalogue: c));
      case (Err(:final failure), _) || (_, Err(:final failure)):
        if (!silent) {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
        }
    }
  }
}
