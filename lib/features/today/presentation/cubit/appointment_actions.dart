import 'package:urclinic_clinic_app/core/error/failure.dart';

/// What the appointment sheet can do to a booking, whichever screen opened
/// it (Today or Schedule). Each returns the failure, or null once saved.
abstract interface class AppointmentActions {
  /// With the reason the holder will read (R17).
  Future<Failure?> cancel(String id, String reason);

  /// Frees a phone booking's time (R70).
  Future<Failure?> openPhoneSlot(String id);
}
