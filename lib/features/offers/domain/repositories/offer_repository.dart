import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';

/// The branch's offers and ad requests (R31, R50). Every change to an
/// offer waits for «حدّث وانشر»; an ad request goes to the admin at once.
abstract interface class OfferRepository {
  Future<Result<List<Offer>>> offers(String branchId, {bool refresh = false});

  /// Adds [offer] when its id is empty, otherwise replaces it.
  Future<Result<Offer>> save(String branchId, Offer offer);

  Future<Result<Offer>> setPaused(
    String branchId,
    String offerId, {
    required bool paused,
  });

  Future<Result<void>> delete(String branchId, String offerId);

  Future<Result<AdHistory>> adRequests(String branchId);

  Future<Result<AdRequest>> requestAd(String branchId, AdSubmission submission);
}
