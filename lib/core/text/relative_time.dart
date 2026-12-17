import 'package:easy_localization/easy_localization.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';

/// When something happened (canvas notifications and emergency rows):
/// minutes within the hour, then "Today, 9:10 am", "Yesterday, …", then
/// the date.
String relativeTime(DateTime at, DateTime now, AppFormat format) {
  final minutes = now.difference(at).inMinutes;
  if (minutes < 60) {
    // ASSUMPTION(design): under a minute reads "a minute ago".
    final n = minutes < 1 ? 1 : minutes;
    return 'time_minutes_ago'.plural(n, args: [format.number(n)]);
  }
  if (isSameDay(at, now)) {
    return 'time_today_at'.tr(namedArgs: {'time': format.time(at)});
  }
  if (isSameDay(at, now.subtract(const Duration(days: 1)))) {
    return 'time_yesterday_at'.tr(namedArgs: {'time': format.time(at)});
  }
  return format.date(at);
}
