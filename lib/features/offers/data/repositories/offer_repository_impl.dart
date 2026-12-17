import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/offers/data/datasources/offer_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/domain/repositories/offer_repository.dart';

final class OfferRepositoryImpl implements OfferRepository {
  const OfferRepositoryImpl(this._remote);

  final OfferRemoteDataSource _remote;

  @override
  Future<Result<List<Offer>>> offers(String branchId, {bool refresh = false}) =>
      guard(() => _remote.offers(branchId, refresh: refresh));

  @override
  Future<Result<Offer>> save(String branchId, Offer offer) =>
      guard(() => _remote.save(branchId, offer));

  @override
  Future<Result<Offer>> setPaused(
    String branchId,
    String offerId, {
    required bool paused,
  }) => guard(() => _remote.setPaused(branchId, offerId, paused: paused));

  @override
  Future<Result<void>> delete(String branchId, String offerId) =>
      guard(() => _remote.delete(branchId, offerId));

  @override
  Future<Result<AdHistory>> adRequests(String branchId) =>
      guard(() => _remote.adRequests(branchId));

  @override
  Future<Result<AdRequest>> requestAd(
    String branchId,
    AdSubmission submission,
  ) => guard(() => _remote.requestAd(branchId, submission));
}
