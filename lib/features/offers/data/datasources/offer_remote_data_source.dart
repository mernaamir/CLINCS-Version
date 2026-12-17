import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';

/// Offers and ad requests for the selected branch. Throws `ApiException`.
abstract interface class OfferRemoteDataSource {
  Future<List<Offer>> offers(String branchId, {bool refresh = false});

  Future<Offer> save(String branchId, Offer offer);

  Future<Offer> setPaused(
    String branchId,
    String offerId, {
    required bool paused,
  });

  Future<void> delete(String branchId, String offerId);

  Future<AdHistory> adRequests(String branchId);

  Future<AdRequest> requestAd(String branchId, AdSubmission submission);
}
