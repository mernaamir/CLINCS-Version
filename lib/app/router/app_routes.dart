/// Route paths. Tabs first, in their fixed order (R63, R72).
abstract final class AppRoutes {
  static const today = '/today';
  static const schedule = '/schedule';
  static const emergency = '/emergency';
  static const more = '/more';

  static const tabs = [today, schedule, emergency, more];

  // Pages pushed inside the open tab, so the tab bar stays (KB R72).
  // Full path: '$tab/$notifications'.
  static const notifications = 'notifications';
  static const clinicProfile = 'clinic-profile';
  static const settings = 'settings';
  static const newBranch = 'new-branch';

  /// `new-branch?create=1` starts an empty branch; without it the page
  /// continues the selected one.
  static const createQuery = 'create';
  static const attendance = 'attendance';
  static const allAppointments = 'all-appointments';
  static const phoneBooking = 'phone-booking';
  static const patients = 'patients';
  static const doctors = 'doctors';
  static const doctorForm = 'doctor';
  static const times = 'times';
  static const offers = 'offers';
  static const offerForm = 'offer';
  static const adRequest = 'ad-request';

  // Auth (phase 2). Reachable while signed out.
  static const signIn = '/sign-in';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const pending = '/pending';

  static const auth = {signIn, register, forgotPassword, pending};
}
