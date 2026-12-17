import 'package:equatable/equatable.dart';

/// Where an offer is in its life (R31): what patients can book with.
enum OfferStatus { active, later, paused, expired }

/// A discount on app bookings at one branch (R31, R32): one speciality
/// and some of its services, or «أخرى» with the clinic's own text.
/// Dates are calendar days, both included.
final class Offer extends Equatable {
  const Offer({
    required this.id,
    required this.percent,
    required this.from,
    required this.to,
    this.specialityId,
    this.serviceIds = const [],
    this.text,
    this.paused = false,
    this.booked = 0,
  });

  final String id;

  /// 1 to 100.
  final int percent;

  /// Null with [text]: «أخرى (اكتب العرض بنفسك)».
  final String? specialityId;
  final List<String> serviceIds;

  /// Shown to patients instead of a service name, up to 60 characters.
  final String? text;
  final DateTime from;
  final DateTime to;
  final bool paused;

  /// App bookings made with it. ASSUMPTION(api): counted by the server
  /// (docs/api/offers.md).
  final int booked;

  bool get isOther => text != null;

  /// [today] is a calendar day: an offer ends after its last day.
  OfferStatus statusOn(DateTime today) {
    if (to.isBefore(today)) return OfferStatus.expired;
    if (paused) return OfferStatus.paused;
    if (from.isAfter(today)) return OfferStatus.later;
    return OfferStatus.active;
  }

  Offer copyWith({String? id, bool? paused, int? booked}) => Offer(
    id: id ?? this.id,
    percent: percent,
    specialityId: specialityId,
    serviceIds: serviceIds,
    text: text,
    from: from,
    to: to,
    paused: paused ?? this.paused,
    booked: booked ?? this.booked,
  );

  @override
  List<Object?> get props => [
    id,
    percent,
    specialityId,
    serviceIds,
    text,
    from,
    to,
    paused,
    booked,
  ];
}
