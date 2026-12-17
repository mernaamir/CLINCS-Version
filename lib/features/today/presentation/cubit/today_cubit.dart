import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/entities/emergency_request.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/repositories/emergency_repository.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/appointment_actions.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_state.dart';

/// Today for the selected branch: appointments, attendance and new
/// emergencies (R64). One instance feeds Today, Attendance and the tab
/// counts, and reloads when the branch changes.
class TodayCubit extends Cubit<TodayState> implements AppointmentActions {
  TodayCubit(this._appointments, this._emergencies, this._clock)
    : super(const TodayState());

  final AppointmentRepository _appointments;
  final EmergencyRepository _emergencies;
  final Clock _clock;
  int _loadRevision = 0;
  int _branchRevision = 0;
  Timer? _nextStart;
  bool _clockActive = false;

  /// Counts the changes made here, so a refresh that started before one
  /// does not overwrite it.
  int _changeRevision = 0;

  void startClock() {
    _clockActive = true;
    syncClock();
  }

  void stopClock() {
    _clockActive = false;
    _nextStart?.cancel();
    _nextStart = null;
  }

  void syncClock() {
    if (!_clockActive || isClosed || state.status != LoadStatus.ready) return;
    emit(state.copyWith(clockRevision: state.clockRevision + 1));
  }

  @override
  void onChange(Change<TodayState> change) {
    super.onChange(change);
    final current = change.currentState;
    final next = change.nextState;
    if (current.status == next.status &&
        current.branchId == next.branchId &&
        identical(current.appointments, next.appointments) &&
        current.clockRevision == next.clockRevision) {
      return;
    }
    _nextStart?.cancel();
    _nextStart = null;
    if (!_clockActive || next.status != LoadStatus.ready) return;
    final now = _clock.now();
    final appointment = next.next(now);
    if (appointment != null) {
      _nextStart = Timer(appointment.at.difference(now), syncClock);
    }
  }

  @override
  Future<void> close() {
    stopClock();
    return super.close();
  }

  Future<void> load(String? branchId) async {
    final revision = ++_loadRevision;
    final sameBranch = branchId == state.branchId;
    if (!sameBranch) _branchRevision++;
    if (branchId == null) {
      emit(const TodayState());
      return;
    }
    emit(
      sameBranch
          ? state.copyWith(status: LoadStatus.loading)
          : TodayState(branchId: branchId),
    );
    final changes = _changeRevision;
    final schedule = await _appointments.today(branchId);
    if (isClosed || revision != _loadRevision) return;
    final requests = switch (await _emergencies.today(branchId)) {
      Err(failure: ServerFailure(statusCode: 501)) =>
        const Ok<List<EmergencyRequest>>([]),
      final result => result,
    };
    if (isClosed || revision != _loadRevision) return;
    switch ((schedule, requests)) {
      case (Ok(value: final day), Ok(value: final emergencies)):
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            appointments: changes == _changeRevision
                ? day.appointments
                : state.appointments,
            closedSlots: day.closedSlots,
            emergencies: emergencies,
          ),
        );
      case (Err(:final failure), _) || (_, Err(:final failure)):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<void> retry() => load(state.branchId);

  void showBranchLoading(LoadStatus status, Failure? failure) {
    _loadRevision++;
    _branchRevision++;
    emit(TodayState(status: status, failure: failure));
  }

  /// Silent reload after a change made in Schedule: the list stays while
  /// it loads, and «تراجع» marks are kept. [fromServer] asks the server
  /// again (the app comes back, or the server refused a stale change).
  Future<void> refresh({bool fromServer = false}) async {
    final branchId = state.branchId;
    if (branchId == null || state.status != LoadStatus.ready) return;
    final changes = _changeRevision;
    final revision = _loadRevision;
    final result = await _appointments.today(branchId, refresh: fromServer);
    if (isClosed || revision != _loadRevision) return;
    if (changes != _changeRevision) return;
    if (result case Ok(value: final day)) {
      emit(
        state.copyWith(
          appointments: day.appointments,
          closedSlots: day.closedSlots,
        ),
      );
    }
  }

  /// "Attended" or "Not attended", saved at once (R16).
  Future<Failure?> markAttendance(String id, AppointmentStatus status) async {
    final before = _appointment(id);
    if (before == null ||
        !before.needsAttendance(_clock.now()) ||
        !_isMarkedStatus(status)) {
      return const ConflictFailure();
    }
    return _saveAttendance(id, status, previous: before.status);
  }

  /// «تراجع»: back to "Confirmed", so it needs attendance again (R16).
  Future<Failure?> undoAttendance(String id) async {
    final current = _appointment(id);
    final before = state.marked[id];
    if (before == null || current == null || !_isMarkedStatus(current.status)) {
      return const ConflictFailure();
    }
    return _saveAttendance(id, before);
  }

  static bool _isMarkedStatus(AppointmentStatus status) =>
      status == AppointmentStatus.attended ||
      status == AppointmentStatus.notAttended;

  Future<Failure?> _saveAttendance(
    String id,
    AppointmentStatus status, {
    AppointmentStatus? previous,
  }) async {
    final branchId = state.branchId;
    if (branchId == null || state.savingAttendance.contains(id)) {
      return const ConflictFailure();
    }
    final revision = _branchRevision;
    emit(state.copyWith(savingAttendance: {...state.savingAttendance, id}));
    final result = await _appointments.setAttendance(id, status);
    if (isClosed || revision != _branchRevision) return null;
    if (result case Err(failure: ConflictFailure())) {
      final refreshed = await _appointments.today(branchId, refresh: true);
      if (isClosed || revision != _branchRevision) return null;
      if (refreshed case Ok(value: final day)) {
        final current = day.appointments.where((a) => a.id == id).firstOrNull;
        _finishAttendance(
          id,
          updated: current,
          replace: true,
          previous: current?.status == _appointment(id)?.status
              ? state.marked[id]
              : null,
        );
      } else {
        _finishAttendance(id);
      }
    } else if (result case Ok(value: final saved)) {
      _finishAttendance(id, updated: saved, replace: true, previous: previous);
    } else {
      _finishAttendance(id);
    }
    return switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
  }

  /// "Arrived" / "Not arrived", or back to new (R71).
  Future<Failure?> setEmergency(String id, EmergencyStatus status) async {
    final index = state.emergencies.indexWhere((r) => r.id == id);
    if (index < 0) return null;
    final before = state.emergencies[index];
    _replaceRequest(before.copyWith(status: status));
    final result = await _emergencies.setStatus(id, status);
    if (result case Err(:final failure)) {
      _replaceRequest(before);
      return failure;
    }
    return null;
  }

  /// Cancels with the reason the holder will read (R17).
  @override
  Future<Failure?> cancel(String id, String reason) async {
    if (state.savingAttendance.contains(id)) return const ConflictFailure();
    return _send(() async {
      final result = await _appointments.cancel(id, reason);
      if (result case Ok(:final value)) {
        _changeRevision++;
        emit(
          state.copyWith(
            appointments: [
              for (final a in state.appointments) a.id == id ? value : a,
            ],
          ),
        );
      }
      return result;
    });
  }

  /// Frees a phone booking's time; it leaves the day.
  @override
  Future<Failure?> openPhoneSlot(String id) => _send(() async {
    final result = await _appointments.openPhoneSlot(id);
    if (result is Ok) {
      _changeRevision++;
      emit(
        state.copyWith(
          appointments: [
            for (final a in state.appointments)
              if (a.id != id) a,
          ],
        ),
      );
    }
    return result;
  });

  void reset() => showBranchLoading(LoadStatus.loading, null);

  Future<Failure?> _send(Future<Result<Object?>> Function() request) async {
    if (state.busy) return null;
    emit(state.copyWith(busy: true));
    final result = await request();
    emit(state.copyWith(busy: false));
    return switch (result) {
      Ok() => null,
      Err(:final failure) => _failed(failure),
    };
  }

  /// A conflict means what is shown is out of date: the day reloads from
  /// the server behind the failure's message.
  // ASSUMPTION(api): Q-7, every 409 is a stale appointment.
  Failure _failed(Failure failure) {
    if (failure is ConflictFailure) refresh(fromServer: true).ignore();
    return failure;
  }

  Appointment? _appointment(String id) {
    for (final a in state.appointments) {
      if (a.id == id) return a;
    }
    return null;
  }

  void _finishAttendance(
    String id, {
    Appointment? updated,
    bool replace = false,
    AppointmentStatus? previous,
  }) {
    final marked = {...state.marked};
    if (replace) {
      _changeRevision++;
      marked.remove(id);
      if (previous != null) marked[id] = previous;
    }
    emit(
      state.copyWith(
        appointments: replace
            ? [
                for (final a in state.appointments)
                  if (a.id != id) a else ?updated,
              ]
            : null,
        marked: marked,
        savingAttendance: {...state.savingAttendance}..remove(id),
      ),
    );
  }

  void _replaceRequest(EmergencyRequest request) => emit(
    state.copyWith(
      emergencies: [
        for (final r in state.emergencies) r.id == request.id ? request : r,
      ],
    ),
  );
}
