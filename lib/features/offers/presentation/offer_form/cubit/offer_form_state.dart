import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/features/offers/domain/services/offer_check.dart';

final class OfferFormState extends Equatable {
  const OfferFormState({
    this.offerId = '',
    this.percent = '',
    this.other = false,
    this.specialityId,
    this.serviceIds = const [],
    this.text = '',
    this.from,
    this.to,
    this.paused = false,
    this.showErrors = false,
    this.saving = false,
    this.failure,
  });

  /// Empty for a new offer.
  final String offerId;

  /// As typed, Latin digits.
  final String percent;

  /// «أخرى (اكتب العرض بنفسك)»: the text replaces the services (R31).
  final bool other;
  final String? specialityId;
  final List<String> serviceIds;
  final String text;
  final DateTime? from;
  final DateTime? to;

  /// Kept as it was when an offer is edited.
  final bool paused;
  final bool showErrors;
  final bool saving;
  final Failure? failure;

  bool get isNew => offerId.isEmpty;

  int? get percentValue => int.tryParse(percent);

  Map<String, String> get gaps => offerGaps(
    percent: percentValue,
    other: other,
    specialityId: specialityId,
    serviceIds: serviceIds,
    text: text,
    from: from,
    to: to,
  );

  /// The code on [field] once «حفظ العرض» was tapped. The dates are
  /// checked as soon as both are set (canvas OfferForm).
  String? gapFor(String field) {
    final code = gaps[field];
    if (showErrors) {
      final rejected = failure;
      return code ??
          (rejected is ValidationFailure ? rejected.firstCodeFor(field) : null);
    }
    return field == OfferField.to && code == OfferGap.order ? code : null;
  }

  bool get hasFieldErrors =>
      gaps.isNotEmpty ||
      switch (failure) {
        ValidationFailure(:final fieldCodes) => fieldCodes.isNotEmpty,
        _ => false,
      };

  OfferFormState copyWith({
    String? percent,
    bool? other,
    String? specialityId,
    bool clearSpeciality = false,
    List<String>? serviceIds,
    String? text,
    DateTime? from,
    DateTime? to,
    bool? showErrors,
    bool? saving,
    Failure? failure,
  }) => OfferFormState(
    offerId: offerId,
    percent: percent ?? this.percent,
    other: other ?? this.other,
    specialityId: clearSpeciality ? null : specialityId ?? this.specialityId,
    serviceIds: serviceIds ?? this.serviceIds,
    text: text ?? this.text,
    from: from ?? this.from,
    to: to ?? this.to,
    paused: paused,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    offerId,
    percent,
    other,
    specialityId,
    serviceIds,
    text,
    from,
    to,
    paused,
    showErrors,
    saving,
    failure,
  ];
}
