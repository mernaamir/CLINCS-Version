import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/status_badge.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/widgets/doctor_text.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';

/// «٢٠٪» / "20%": the sign follows the interface (KB R31).
String percentLabel(BuildContext context, int percent) => 'offers_percent'.tr(
  namedArgs: {'n': AppFormat.of(context).number(percent)},
);

/// «١ – ٣١ ديسمبر ٢٠٢٦», «٢٩ نوفمبر – ١٥ يناير ٢٠٢٧» (canvas Offers,
/// AdRequest): what the two ends share is said once, at the end.
String dateRange(
  BuildContext context,
  DateTime from,
  DateTime to, {
  bool withWeekday = false,
  bool withYear = true,
}) {
  final f = AppFormat.of(context);
  final sameYear = from.year == to.year;
  final end = f.date(
    to,
    withWeekday: withWeekday,
    withYear: withYear || !sameYear,
  );
  if (sameYear && from.month == to.month && !withWeekday) {
    return '${f.number(from.day)} – $end';
  }
  final start = sameYear && from.month == to.month
      ? '${f.weekday(from)} ${f.number(from.day)}'
      : f.date(from, withWeekday: withWeekday, withYear: !sameYear);
  return '$start – $end';
}

/// What patients read on the offer: its services, or the clinic's text.
String offerTitle(BuildContext context, Offer offer, Catalogue catalogue) {
  if (offer.text case final text?) return text;
  final speciality = catalogue.speciality(offer.specialityId ?? '');
  return serviceNames(context, speciality, offer.serviceIds);
}

String serviceNames(
  BuildContext context,
  Speciality? speciality,
  List<String> serviceIds,
) => AppFormat.of(context).list([
  for (final s in speciality?.services ?? const <Service>[])
    if (serviceIds.contains(s.id)) localName(context, s.name),
]);

({String label, StatusTone tone}) offerStatus(OfferStatus status) =>
    switch (status) {
      OfferStatus.active => (
        label: 'offers_status_active'.tr(),
        tone: StatusTone.success,
      ),
      OfferStatus.later => (
        label: 'offers_status_later'.tr(),
        tone: StatusTone.info,
      ),
      OfferStatus.paused => (
        label: 'offers_status_paused'.tr(),
        tone: StatusTone.warning,
      ),
      OfferStatus.expired => (
        label: 'offers_status_expired'.tr(),
        tone: StatusTone.neutral,
      ),
    };
