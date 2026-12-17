import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';

/// What «عرض جديد» or «تعديل العرض» opens with.
final class OfferFormArgs {
  const OfferFormArgs({
    required this.branchId,
    required this.catalogue,
    this.offer,
  });

  final String branchId;
  final Catalogue catalogue;

  /// Null for a new offer.
  final Offer? offer;
}
