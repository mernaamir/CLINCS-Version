/// The fields of an offer, as the server names them in a 422.
abstract final class OfferField {
  static const percent = 'percent';
  static const speciality = 'speciality';
  static const services = 'services';
  static const text = 'text';
  static const from = 'from';
  static const to = 'to';
}

/// Why a field fails.
abstract final class OfferGap {
  static const required = 'required';
  static const range = 'range';
  static const length = 'length';
  static const order = 'order';
}

/// R31: the offer text is at most this long.
const offerTextLimit = 60;

/// What keeps an offer from saving (R31, R32), field → code, top to
/// bottom. [other] is «أخرى (اكتب العرض بنفسك)»; whitespace is empty.
Map<String, String> offerGaps({
  required int? percent,
  required bool other,
  required String? specialityId,
  required List<String> serviceIds,
  required String text,
  required DateTime? from,
  required DateTime? to,
}) {
  final gaps = <String, String>{};
  if (percent == null) {
    gaps[OfferField.percent] = OfferGap.required;
  } else if (percent < 1 || percent > 100) {
    gaps[OfferField.percent] = OfferGap.range;
  }
  if (other) {
    final t = text.trim();
    if (t.isEmpty) {
      gaps[OfferField.text] = OfferGap.required;
    } else if (t.runeCount > offerTextLimit) {
      gaps[OfferField.text] = OfferGap.length;
    }
  } else if (specialityId == null) {
    gaps[OfferField.speciality] = OfferGap.required;
  } else if (serviceIds.isEmpty) {
    gaps[OfferField.services] = OfferGap.required;
  }
  if (from == null) gaps[OfferField.from] = OfferGap.required;
  if (to == null) {
    gaps[OfferField.to] = OfferGap.required;
  } else if (from != null && !to.isAfter(from)) {
    gaps[OfferField.to] = OfferGap.order;
  }
  return gaps;
}

extension on String {
  /// Characters as the clinic sees them, not UTF-16 units.
  int get runeCount => runes.length;
}
