/// The app's only source of "now". Inject it; never call `DateTime.now()`
/// elsewhere (enforced by test/core/architecture_test.dart).
abstract interface class Clock {
  /// Kuwait wall-clock time (R2).
  DateTime now();
}

/// Kuwait is UTC+3 with no daylight saving. Booking dates always use this
/// wall clock, whatever the device's own time zone (R2).
final class KuwaitClock implements Clock {
  const KuwaitClock();

  @override
  DateTime now() => kuwaitWallTime(DateTime.now().toUtc());
}

/// [utc] as Kuwait wall-clock time, without a time zone attached.
DateTime kuwaitWallTime(DateTime utc) {
  final k = utc.toUtc().add(const Duration(hours: 3));
  return DateTime(
    k.year,
    k.month,
    k.day,
    k.hour,
    k.minute,
    k.second,
    k.millisecond,
  );
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
