import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';

final class ScheduleState extends Equatable {
  const ScheduleState({
    this.status = LoadStatus.loading,
    this.branchId,
    this.doctors = const [],
    this.doctorId,
    this.strip = const [],
    this.date,
    this.picked,
    this.busy = false,
    this.revision = 0,
    this.failure,
  });

  final LoadStatus status;
  final String? branchId;

  /// The branch's doctors, each once (CM-SCHED-02).
  final List<Doctor> doctors;
  final String? doctorId;

  /// Fourteen days from today for the chosen doctor (R66).
  final List<DoctorDay> strip;

  /// The chosen date.
  final DateTime? date;

  /// The chosen date when it is past the strip (the calendar, up to 90
  /// days).
  final DoctorDay? picked;

  /// A booking, closing or opening is on its way.
  final bool busy;

  /// Goes up after every saved change, so Today can reload.
  final int revision;
  final Failure? failure;

  Doctor? get doctor => doctors.where((d) => d.id == doctorId).firstOrNull;

  /// The chosen date's starts.
  DoctorDay? get day {
    final date = this.date;
    if (date == null) return null;
    for (final d in strip) {
      if (isSameDay(d.date, date)) return d;
    }
    return picked != null && isSameDay(picked!.date, date) ? picked : null;
  }

  ScheduleState copyWith({
    LoadStatus? status,
    List<Doctor>? doctors,
    String? doctorId,
    List<DoctorDay>? strip,
    DateTime? date,
    DoctorDay? picked,
    bool clearPicked = false,
    bool? busy,
    int? revision,
    Failure? failure,
  }) => ScheduleState(
    status: status ?? this.status,
    branchId: branchId,
    doctors: doctors ?? this.doctors,
    doctorId: doctorId ?? this.doctorId,
    strip: strip ?? this.strip,
    date: date ?? this.date,
    picked: clearPicked ? null : picked ?? this.picked,
    busy: busy ?? this.busy,
    revision: revision ?? this.revision,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [
    status,
    branchId,
    doctors,
    doctorId,
    strip,
    date,
    picked,
    busy,
    revision,
    failure,
  ];
}
