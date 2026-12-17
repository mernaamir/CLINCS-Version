import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';

final class DeleteDoctorState extends Equatable {
  const DeleteDoctorState({
    this.status = LoadStatus.loading,
    this.upcoming = const [],
    this.busy = false,
    this.cancelled = 0,
    this.failure,
  });

  final LoadStatus status;

  /// The doctor's bookings from now on (R40).
  final List<Appointment> upcoming;
  final bool busy;

  /// Bookings this sheet cancelled, so the app reloads the other views.
  final int cancelled;
  final Failure? failure;

  /// «حذف الطبيب» works once nobody is left (R40).
  bool get canDelete => status == LoadStatus.ready && upcoming.isEmpty;

  DeleteDoctorState copyWith({
    LoadStatus? status,
    List<Appointment>? upcoming,
    bool? busy,
    int? cancelled,
    Failure? failure,
  }) => DeleteDoctorState(
    status: status ?? this.status,
    upcoming: upcoming ?? this.upcoming,
    busy: busy ?? this.busy,
    cancelled: cancelled ?? this.cancelled,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [status, upcoming, busy, cancelled, failure];
}

/// Deleting a doctor (R40, CM-DOC-05): their upcoming patients first,
/// each cancelled alone or all at once with a reason that is required,
/// then the deletion, which is immediate.
class DeleteDoctorCubit extends Cubit<DeleteDoctorState> {
  DeleteDoctorCubit(this._catalogue, this._appointments)
    : super(const DeleteDoctorState());

  final CatalogueRepository _catalogue;
  final AppointmentRepository _appointments;

  late String _branchId;
  late String _doctorId;

  Future<void> load(String branchId, String doctorId) async {
    _branchId = branchId;
    _doctorId = doctorId;
    emit(const DeleteDoctorState());
    await _fetch();
  }

  Future<void> retry() => load(_branchId, _doctorId);

  Future<Failure?> cancel(Appointment appointment, String reason) =>
      _cancel([appointment], reason);

  Future<Failure?> cancelAll(String reason) => _cancel(state.upcoming, reason);

  Future<Failure?> delete() async {
    if (state.busy || !state.canDelete) {
      return const ConflictFailure(code: 'doctor_has_bookings');
    }
    emit(state.copyWith(busy: true));
    final result = await _catalogue.deleteDoctor(_branchId, _doctorId);
    if (isClosed) return null;
    emit(state.copyWith(busy: false));
    if (result case Err(:final failure)) {
      // A booking may have come in meanwhile: show it.
      await _fetch();
      return failure;
    }
    return null;
  }

  Future<Failure?> _cancel(List<Appointment> items, String reason) async {
    final trimmed = reason.trim();
    if (trimmed.isEmpty) return const ValidationFailure();
    if (state.busy) return const ConflictFailure();
    emit(state.copyWith(busy: true));
    Failure? failure;
    var done = 0;
    for (final a in items) {
      final result = await _appointments.cancel(a.id, trimmed);
      if (result case Err(failure: final f)) {
        failure = f;
        break;
      }
      done++;
    }
    if (isClosed) return failure;
    emit(state.copyWith(cancelled: state.cancelled + done));
    await _fetch();
    if (!isClosed) emit(state.copyWith(busy: false));
    return failure;
  }

  Future<void> _fetch() async {
    final result = await _catalogue.upcoming(_branchId, _doctorId);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: LoadStatus.ready, upcoming: value));
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }
}
