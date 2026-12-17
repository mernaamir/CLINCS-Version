import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/shared/week_guard.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_state.dart';

/// «أوقات المواعيد» for the selected branch (canvas Times, R21, R22): one
/// doctor at a time, their weekly starts and their leave. Each week edit
/// is saved at once as a draft for «حدّث وانشر».
class TimesCubit extends Cubit<TimesState> implements WeekEditing {
  TimesCubit(this._catalogue, this._appointments, this._clock)
    : super(const TimesState());

  final CatalogueRepository _catalogue;
  final AppointmentRepository _appointments;
  final Clock _clock;
  final _weekWrites = <(String, String), Future<void>>{};
  final _savedWeeks = <(String, String), Week>{};
  int _sessionRevision = 0;

  /// ASSUMPTION(design): leave can be set up to 90 days ahead, the reach
  /// of «كل المواعيد» (STATUS D-049).
  static const reachDays = 90;

  DateTime get today => dateOnly(_clock.now());
  DateTime get lastDate => today.add(const Duration(days: reachDays));

  Future<void> load(String? branchId) async {
    if (branchId == null) {
      emit(const TimesState());
      return;
    }
    final same = branchId == state.branchId;
    emit(
      TimesState(
        branchId: branchId,
        catalogue: same ? state.catalogue : const Catalogue(),
        selectedId: same ? state.selectedId : null,
        revision: state.revision,
        drafts: state.drafts,
      ),
    );
    await _fetch(branchId);
  }

  Future<void> retry() => load(state.branchId);

  /// Silent reload after a change made elsewhere (a doctor edited, a
  /// booking cancelled).
  Future<void> refresh() async {
    final branchId = state.branchId;
    if (branchId == null || state.status != LoadStatus.ready) return;
    if (_weekWrites.containsKey((branchId, state.selectedId))) return;
    await _fetch(branchId, silent: true);
  }

  void reset() {
    _sessionRevision++;
    _weekWrites.clear();
    _savedWeeks.clear();
    emit(const TimesState());
  }

  Future<void> select(String doctorId) async {
    if (doctorId == state.selectedId) return;
    emit(
      state.copyWith(
        selectedId: doctorId,
        upcoming: const [],
        leaves: const [],
      ),
    );
    await _details(silent: false);
  }

  // ---- Weekly starts (R21)

  @override
  bool isBooked(int day, int minute) => state.guard.isBooked(day, minute);

  @override
  WeekRefusal? setWorking(int day, {required bool working}) {
    if (!working && state.guard.dayHasBookings(day)) return WeekRefusal.booked;
    unawaited(_save(state.week.setWorking(day, working: working)));
    return null;
  }

  @override
  void addStart(int day, int minute) =>
      unawaited(_save(state.week.addStart(day, minute)));

  @override
  WeekRefusal? replaceStart(int day, int from, int to) {
    if (state.guard.isBooked(day, from)) return WeekRefusal.booked;
    unawaited(_save(state.week.replaceStart(day, from, to)));
    return null;
  }

  @override
  WeekRefusal? removeStart(int day, int minute) {
    if (state.guard.isBooked(day, minute)) return WeekRefusal.booked;
    unawaited(_save(state.week.removeStart(day, minute)));
    return null;
  }

  @override
  WeekRefusal? copySunday() {
    if (state.guard.copyLosesBooking(state.week)) {
      return WeekRefusal.bookedCopy;
    }
    unawaited(_save(state.week.copySunday()));
    return null;
  }

  /// Shows [week] at once and saves it; a refusal puts the last saved
  /// week back and is shown once.
  Future<void> _save(Week week) async {
    final branchId = state.branchId;
    final doctor = state.doctor;
    if (branchId == null || doctor == null) return;
    final key = (branchId, doctor.id);
    final session = _sessionRevision;
    final previous = _weekWrites[key] ?? Future<void>.value();
    _savedWeeks.putIfAbsent(key, () => doctor.week);
    emit(state.copyWith(catalogue: _withWeek(doctor.id, week)));
    // The editor can emit several full weeks before a network write returns.
    // Save them in order so each request uses the preceding branch revision.
    late final Future<void> write;
    write = previous.then((_) async {
      if (isClosed || session != _sessionRevision) return;
      final result = await _catalogue.saveWeek(branchId, doctor.id, week);
      if (isClosed || session != _sessionRevision) return;
      final last = identical(_weekWrites[key], write);
      if (result is Ok) _savedWeeks[key] = week;
      final saved = _savedWeeks[key]!;
      if (last) {
        unawaited(_weekWrites.remove(key));
        _savedWeeks.remove(key);
      }
      if (state.branchId != branchId) return;
      switch (result) {
        case Ok():
          _bump(draft: true);
        case Err(:final failure):
          emit(
            state.copyWith(
              catalogue: last ? _withWeek(doctor.id, saved) : null,
              saveFailure: failure,
            ),
          );
      }
    });
    _weekWrites[key] = write;
    await write;
  }

  Catalogue _withWeek(String doctorId, Week week) => Catalogue(
    specialities: state.catalogue.specialities,
    doctors: [
      for (final d in state.catalogue.doctors)
        d.id == doctorId ? d.copyWith(week: week) : d,
    ],
  );

  // ---- Leave (R21)

  /// «+ إضافة إجازة»: [from] to [to], both included. Hides those days'
  /// starts from patients after «حدّث وانشر»; bookings already there
  /// stay until cancelled (canvas LeaveSheet).
  Future<Failure?> addLeave(DateTime from, DateTime to) => _leaveChange(
    (branchId, doctorId) => _catalogue.addLeave(branchId, doctorId, from, to),
  );

  /// The trash icon: the days get their weekly starts back (SRS).
  Future<Failure?> deleteLeave(String leaveId) =>
      _leaveChange((branchId, _) => _catalogue.deleteLeave(branchId, leaveId));

  /// «تأكيد إلغاء مواعيدهم»: cancels the app bookings on [from]…[to] with
  /// [reason]; each patient is told (canvas LeaveSheet). Phone bookings
  /// stay: the clinic calls them itself.
  Future<Failure?> cancelBookingsIn(
    DateTime from,
    DateTime to,
    String reason,
  ) async {
    Failure? failure;
    for (final a in state.bookingsIn(from, to).app) {
      final result = await _appointments.cancel(a.id, reason.trim());
      if (result case Err(failure: final f)) {
        failure = f;
        break;
      }
    }
    if (isClosed) return failure;
    _bump(draft: false);
    await _details(silent: true);
    return failure;
  }

  Future<Failure?> _leaveChange(
    Future<Result<Object?>> Function(String branchId, String doctorId) run,
  ) async {
    final branchId = state.branchId;
    final doctorId = state.selectedId;
    if (branchId == null || doctorId == null) return const UnknownFailure();
    final result = await run(branchId, doctorId);
    if (isClosed) return null;
    await _details(silent: true);
    switch (result) {
      case Ok():
        // ASSUMPTION(api): leave changes the starts patients see, so it
        // waits for «حدّث وانشر» like the week (STATUS D-048).
        _bump(draft: true);
        return null;
      case Err(:final failure):
        return failure;
    }
  }

  void _bump({required bool draft}) => emit(
    state.copyWith(
      revision: state.revision + 1,
      drafts: draft ? state.drafts + 1 : state.drafts,
    ),
  );

  Future<void> _fetch(String branchId, {bool silent = false}) async {
    final result = await _catalogue.catalogue(branchId);
    if (isClosed || state.branchId != branchId) return;
    switch (result) {
      case Ok(:final value):
        final kept = value.doctor(state.selectedId ?? '') != null;
        final selected = kept
            ? state.selectedId
            : value.doctors.firstOrNull?.id;
        emit(
          TimesState(
            status: LoadStatus.ready,
            branchId: branchId,
            catalogue: value,
            selectedId: selected,
            upcoming: kept ? state.upcoming : const [],
            leaves: kept ? state.leaves : const [],
            revision: state.revision,
            drafts: state.drafts,
          ),
        );
        await _details(silent: silent);
      case Err(:final failure):
        if (!silent) {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
        }
    }
  }

  /// The selected doctor's bookings and leave.
  Future<void> _details({required bool silent}) async {
    final branchId = state.branchId;
    final doctorId = state.selectedId;
    if (branchId == null || doctorId == null) return;
    final (upcoming, leaves) = (
      await _catalogue.upcoming(branchId, doctorId),
      await _catalogue.leaves(branchId, doctorId),
    );
    if (isClosed ||
        state.branchId != branchId ||
        state.selectedId != doctorId) {
      return;
    }
    switch ((upcoming, leaves)) {
      case (Ok(value: final u), Ok(value: final l)):
        emit(state.copyWith(upcoming: u, leaves: l));
      case (Err(:final failure), _) || (_, Err(:final failure)):
        if (!silent) {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
        }
    }
  }
}
