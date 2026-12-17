import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';

typedef BlockedStart = ({
  String branchId,
  DateTime date,
  String? id,
  String? doctorId,
  DateTime? at,
});

final class ClinicWorkspace {
  const ClinicWorkspace({
    required this.clinic,
    required this.appointments,
    required this.blocked,
    required this.newBookings,
    required this.hasEmergencies,
    this.phoneBookings = const [],
    this.profiles = const {},
    this.departments = const {},
    this.doctors = const {},
    this.leaves = const {},
    this.timeOverrides = const {},
    this.offers = const {},
    this.adHistories = const {},
    this.blankProfile = const ProfileData(profile: BranchProfile()),
  });

  final ClinicBranches clinic;
  final List<Appointment> appointments;
  final List<Appointment> phoneBookings;
  final List<BlockedStart> blocked;
  final Set<String> newBookings;
  final bool hasEmergencies;

  /// «ملف العيادة» of each branch, by branch id.
  final Map<String, ProfileData> profiles;

  /// Each branch's specialities and services, by branch id.
  final Map<String, List<Speciality>> departments;
  final Map<String, List<DoctorProfile>> doctors;
  final Map<(String, String), List<Leave>> leaves;
  final Map<(String, String), Map<DateTime, WeekDay>> timeOverrides;
  final Map<String, List<Offer>> offers;
  final Map<String, AdHistory> adHistories;

  /// A form for a branch not created yet: the lists and the account logo.
  final ProfileData blankProfile;

  Catalogue catalogueOf(String branchId) => Catalogue(
    specialities: departments[branchId] ?? const [],
    doctors: doctors[branchId] ?? const [],
  );

  List<Doctor> scheduleDoctorsOf(String branchId) {
    final catalogue = catalogueOf(branchId);
    return [
      for (final profile in catalogue.doctors)
        Doctor(
          id: profile.id,
          name: profile.name,
          specialities: [
            for (final membership in profile.memberships)
              ?catalogue.speciality(membership.specialityId),
          ],
        ),
    ];
  }

  /// Leave takes precedence over a times exception and the weekly plan.
  ({bool onLeave, WeekDay hours}) doctorPlanOn(
    String branchId,
    DoctorProfile doctor,
    DateTime date,
  ) {
    final key = (branchId, doctor.id);
    if (leaves[key]?.any((leave) => leave.covers(date)) ?? false) {
      return (onLeave: true, hours: const WeekDay());
    }
    return (
      onLeave: false,
      hours:
          timeOverrides[key]?[dateOnly(date)] ?? doctor.week[weekIndexOf(date)],
    );
  }

  /// A branch's appointments from [from] to [to], whole days, by start.
  List<Appointment> appointmentsOf(
    String branchId,
    DateTime from,
    DateTime to,
  ) {
    final start = dateOnly(from);
    final end = dateOnly(to);
    return [...appointments, ...phoneBookings].where((appointment) {
      final day = dateOnly(appointment.at);
      return appointment.branchId == branchId &&
          !day.isBefore(start) &&
          !day.isAfter(end);
    }).toList()..sort((a, b) => a.at.compareTo(b.at));
  }

  /// How many of a branch's times are closed on [day].
  int closedTimesOn(String branchId, DateTime day) => blocked
      .where((slot) => slot.branchId == branchId && isSameDay(slot.date, day))
      .length;

  ClinicWorkspace copyWith({
    ClinicBranches? clinic,
    List<Appointment>? appointments,
    List<Appointment>? phoneBookings,
    List<BlockedStart>? blocked,
    Map<String, ProfileData>? profiles,
    Map<String, List<Speciality>>? departments,
    Map<String, List<DoctorProfile>>? doctors,
    Map<(String, String), List<Leave>>? leaves,
    Map<String, List<Offer>>? offers,
  }) => ClinicWorkspace(
    clinic: clinic ?? this.clinic,
    appointments: appointments ?? this.appointments,
    phoneBookings: phoneBookings ?? this.phoneBookings,
    blocked: blocked ?? this.blocked,
    newBookings: newBookings,
    hasEmergencies: hasEmergencies,
    profiles: profiles ?? this.profiles,
    departments: departments ?? this.departments,
    doctors: doctors ?? this.doctors,
    leaves: leaves ?? this.leaves,
    timeOverrides: timeOverrides,
    offers: offers ?? this.offers,
    adHistories: adHistories,
    blankProfile: blankProfile,
  );
}
