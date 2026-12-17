import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';

abstract final class OfferModel {
  static Offer? fromApi(Object? row) {
    if (row
        case {
              'id': final int id,
              'discount': final int discount,
              'from': final String from,
              'to': final String to,
              'serviceIds': final List<Object?> services,
            } &&
            final Map<String, Object?> fields) {
      final start = DateTime.tryParse(from);
      final end = DateTime.tryParse(to);
      if (start == null || end == null) return null;
      final speciality = fields['specialityId'];
      final text = fields['text'];
      final paused = fields['paused'];
      final booked = fields['booked'];
      return Offer(
        id: id.toString(),
        percent: discount,
        from: dateOnly(start),
        to: dateOnly(end),
        specialityId: speciality is int ? speciality.toString() : null,
        serviceIds: List.unmodifiable(
          services.whereType<int>().map((id) => id.toString()),
        ),
        text: speciality == null && text is String && text.trim().isNotEmpty
            ? text
            : null,
        paused: paused is String && paused.isNotEmpty,
        booked: booked is int ? booked : 0,
      );
    }
    return null;
  }

  static Map<String, Object?> toApi(Offer offer) => {
    'discount': offer.percent,
    'serviceIds': offer.serviceIds.map(int.parse).toList(),
    'from': _apiDate(offer.from),
    'to': _apiDate(offer.to),
    'specialityId': int.tryParse(offer.specialityId ?? ''),
    'text': ?offer.text,
  };

  static String _apiDate(DateTime date) =>
      date.toIso8601String().substring(0, 10);
}
