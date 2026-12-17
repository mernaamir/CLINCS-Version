import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/features/all_appointments/all_appointments_injection.dart';
import 'package:urclinic_clinic_app/features/appointments/appointments_injection.dart';
import 'package:urclinic_clinic_app/features/auth/auth_injection.dart';
import 'package:urclinic_clinic_app/features/branches/branches_injection.dart';
import 'package:urclinic_clinic_app/features/doctors/doctors_injection.dart';
import 'package:urclinic_clinic_app/features/emergency/emergency_injection.dart';
import 'package:urclinic_clinic_app/features/new_branch/new_branch_injection.dart';
import 'package:urclinic_clinic_app/features/notifications/notifications_injection.dart';
import 'package:urclinic_clinic_app/features/offers/offers_injection.dart';
import 'package:urclinic_clinic_app/features/patients/patients_injection.dart';
import 'package:urclinic_clinic_app/features/profile/profile_injection.dart';
import 'package:urclinic_clinic_app/features/schedule/schedule_injection.dart';
import 'package:urclinic_clinic_app/features/settings/settings_injection.dart';
import 'package:urclinic_clinic_app/features/today/today_injection.dart';
import 'package:urclinic_clinic_app/features/workspace/workspace_injection.dart';

/// DI composition root. `main()` and `test/di/di_test.dart` call this same
/// function, so a missing registration fails a test, not a device.
Future<void> configureDependencies() async {
  await setupCoreDependencies(sl);
  registerAuthDependencies(sl);
  registerWorkspaceDependencies(sl);
  registerAppointmentDependencies(sl);
  registerBranchDependencies(sl);
  registerEmergencyDependencies(sl);
  registerNotificationDependencies(sl);
  registerOffersDependencies(sl);
  registerTodayDependencies(sl);
  registerScheduleDependencies(sl);
  registerPatientsDependencies(sl);
  registerAllAppointmentsDependencies(sl);
  registerDoctorsDependencies(sl);
  registerProfileDependencies(sl);
  registerSettingsDependencies(sl);
  registerNewBranchDependencies(sl);
}
