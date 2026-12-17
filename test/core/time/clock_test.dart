import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';

void main() {
  test('Kuwait is UTC+3 without daylight saving (R2)', () {
    expect(
      kuwaitWallTime(DateTime.utc(2026, 12, 6, 21, 30)),
      DateTime(2026, 12, 7, 0, 30),
    );
    expect(
      kuwaitWallTime(DateTime.utc(2026, 7, 1, 9)),
      DateTime(2026, 7, 1, 12),
    );
  });

  test('the wall time carries no time zone', () {
    expect(kuwaitWallTime(DateTime.utc(2026)).isUtc, isFalse);
  });

  test('dates compare by day', () {
    final a = DateTime(2026, 12, 6, 23, 59);
    expect(isSameDay(a, DateTime(2026, 12, 6)), isTrue);
    expect(isSameDay(a, DateTime(2026, 12, 7)), isFalse);
    expect(dateOnly(a), DateTime(2026, 12, 6));
  });
}
