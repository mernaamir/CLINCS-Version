import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';

/// The weekly starts that carry an upcoming booking. A booked start is
/// neither changed nor deleted until its booking is cancelled with a
/// reason (SRS, booked times).
final class WeekGuard {
  WeekGuard(List<Appointment> upcoming)
    : _booked = {
        for (final a in upcoming)
          (weekIndexOf(a.at), a.at.hour * 60 + a.at.minute),
      };

  static final none = WeekGuard(const []);

  final Set<(int, int)> _booked;

  bool isBooked(int day, int minute) => _booked.contains((day, minute));

  bool dayHasBookings(int day) => _booked.any((b) => b.$1 == day);

  /// Whether «نسخ أوقات الأحد» would drop a booked start.
  bool copyLosesBooking(Week week) => _booked.any(
    (b) => b.$1 != 0 && week[b.$1].working && !week.first.starts.contains(b.$2),
  );
}

/// Why a week edit was refused.
enum WeekRefusal {
  /// The start carries a booking.
  booked,

  /// Copying Sunday would drop a booked start on another day.
  bookedCopy,
}

/// What a screen does with an edit of the week. A refusal comes back when
/// a booked start would change (SRS, booked times).
abstract interface class WeekEditing {
  bool isBooked(int day, int minute);

  WeekRefusal? setWorking(int day, {required bool working});

  void addStart(int day, int minute);

  WeekRefusal? replaceStart(int day, int from, int to);

  WeekRefusal? removeStart(int day, int minute);

  WeekRefusal? copySunday();
}
