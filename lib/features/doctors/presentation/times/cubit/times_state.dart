import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/week_guard.dart';

/// The bookings that fall on a leave's dates (canvas LeaveSheet): those
/// made in the app are cancelled with a reason; the clinic calls the
/// phone ones itself.
final class LeaveBookings extends Equatable {
  const LeaveBookings({this.app = const [], this.phone = const []});

  factory LeaveBookings.of(
    List<Appointment> upcoming,
    DateTime from,
    DateTime to,
  ) {
    final leave = Leave(id: '', doctorId: '', from: from, to: to);
    final inside = [
      for (final a in upcoming)
        if (leave.covers(a.at)) a,
    ];
    return LeaveBookings(
      app: [
        for (final a in inside)
          if (!a.isPhone) a,
      ],
      phone: [
        for (final a in inside)
          if (a.isPhone) a,
      ],
    );
  }

  final List<Appointment> app;
  final List<Appointment> phone;

  int get count => app.length + phone.length;
  bool get isEmpty => count == 0;

  @override
  List<Object?> get props => [app, phone];
}

final class TimesState extends Equatable {
  const TimesState({
    this.status = LoadStatus.loading,
    this.branchId,
    this.catalogue = const Catalogue(),
    this.selectedId,
    this.upcoming = const [],
    this.leaves = const [],
    this.failure,
    this.saveFailure,
    this.revision = 0,
    this.drafts = 0,
  });

  final LoadStatus status;
  final String? branchId;
  final Catalogue catalogue;

  /// The doctor whose times show (canvas Times: one at a time).
  final String? selectedId;

  /// Their confirmed bookings from now on: booked starts can't change.
  final List<Appointment> upcoming;

  /// Their leave that has not ended, earliest first.
  final List<Leave> leaves;
  final Failure? failure;

  /// A week edit the server refused; the page shows it once.
  final Failure? saveFailure;

  /// Goes up after any saved change (see DoctorsState.revision).
  final int revision;

  /// Goes up after a change that waits for «حدّث وانشر».
  final int drafts;

  DoctorProfile? get doctor =>
      selectedId == null ? null : catalogue.doctor(selectedId!);

  Week get week => doctor?.week ?? emptyWeek;

  WeekGuard get guard => WeekGuard(upcoming);

  LeaveBookings bookingsIn(DateTime from, DateTime to) =>
      LeaveBookings.of(upcoming, from, to);

  TimesState copyWith({
    LoadStatus? status,
    Catalogue? catalogue,
    String? selectedId,
    List<Appointment>? upcoming,
    List<Leave>? leaves,
    Failure? failure,
    Failure? saveFailure,
    int? revision,
    int? drafts,
  }) => TimesState(
    status: status ?? this.status,
    branchId: branchId,
    catalogue: catalogue ?? this.catalogue,
    selectedId: selectedId ?? this.selectedId,
    upcoming: upcoming ?? this.upcoming,
    leaves: leaves ?? this.leaves,
    failure: failure ?? this.failure,
    saveFailure: saveFailure,
    revision: revision ?? this.revision,
    drafts: drafts ?? this.drafts,
  );

  @override
  List<Object?> get props => [
    status,
    branchId,
    catalogue,
    selectedId,
    upcoming,
    leaves,
    failure,
    saveFailure,
    revision,
    drafts,
  ];
}
