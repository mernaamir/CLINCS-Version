import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:urclinic_clinic_app/core/text/bidi_isolate.dart';

/// The one formatter for dates, times, numbers and phones (plan §10, §12).
///
/// Arabic shows Eastern Arabic digits; English shows Latin digits. This
/// differs from Englizia on purpose: URCLINIC's knowledge base asks for
/// Arabic digits in the Arabic interface (plan §10).
final class AppFormat {
  const AppFormat(this.languageCode);

  factory AppFormat.of(BuildContext context) =>
      AppFormat(context.locale.languageCode);

  final String languageCode;

  bool get _isArabic => languageCode == 'ar';

  static const _arabicZero = 0x0660;

  /// Digits in the interface language.
  String number(Object value) {
    final text = value.toString();
    if (!_isArabic) return text;
    return text.replaceAllMapped(
      RegExp('[0-9]'),
      (m) => String.fromCharCode(_arabicZero + int.parse(m[0]!)),
    );
  }

  /// "Sunday 1 November" / its Arabic form, with optional weekday and year.
  String date(DateTime d, {bool withWeekday = false, bool withYear = false}) {
    final parts = [
      if (withWeekday) weekday(d),
      number(d.day),
      month(d.month),
      if (withYear) number(d.year),
    ];
    return parts.join(' ');
  }

  /// 12-hour clock, start time only, full period word (R3). Noon begins
  /// the PM period.
  String time(DateTime d) => '${clock(d)} ${period(d)}';

  /// "صباحًا" / "مساءً": noon begins the PM period.
  String period(DateTime d) => d.hour < 12 ? 'time_am'.tr() : 'time_pm'.tr();

  /// Short slot label without the period: "4:30".
  String clock(DateTime d) {
    final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    return number('$hour:$minute');
  }

  /// Kuwaiti number, always left-to-right: +965 5000 1234.
  String phone(String digits) {
    final clean = digits.replaceAll(RegExp(r'\D'), '');
    final local = clean.length > 8 ? clean.substring(clean.length - 8) : clean;
    final grouped = local.length == 8
        ? '${local.substring(0, 4)} ${local.substring(4)}'
        : local;
    // Eastern Arabic digits are "Arabic numbers" to the bidi algorithm:
    // even inside a left-to-right isolate, the spaces between groups turn
    // right-to-left and the groups swap. A mark after each space keeps the
    // order.
    final shown = number('965 $grouped');
    return BidiIsolate.ltr(
      '+${_isArabic ? shown.replaceAll(' ', ' ${BidiIsolate.lrm}') : shown}',
    );
  }

  /// Items joined with the language's comma: «أ، ب» / "a, b".
  String list(Iterable<String> items) =>
      items.join('common_list_separator'.tr());

  /// DateTime.weekday: 1 = Monday … 7 = Sunday.
  String weekday(DateTime d) => switch (d.weekday) {
    DateTime.monday => 'date_weekday_monday'.tr(),
    DateTime.tuesday => 'date_weekday_tuesday'.tr(),
    DateTime.wednesday => 'date_weekday_wednesday'.tr(),
    DateTime.thursday => 'date_weekday_thursday'.tr(),
    DateTime.friday => 'date_weekday_friday'.tr(),
    DateTime.saturday => 'date_weekday_saturday'.tr(),
    _ => 'date_weekday_sunday'.tr(),
  };

  String month(int month) => switch (month) {
    1 => 'date_month_january'.tr(),
    2 => 'date_month_february'.tr(),
    3 => 'date_month_march'.tr(),
    4 => 'date_month_april'.tr(),
    5 => 'date_month_may'.tr(),
    6 => 'date_month_june'.tr(),
    7 => 'date_month_july'.tr(),
    8 => 'date_month_august'.tr(),
    9 => 'date_month_september'.tr(),
    10 => 'date_month_october'.tr(),
    11 => 'date_month_november'.tr(),
    _ => 'date_month_december'.tr(),
  };
}
