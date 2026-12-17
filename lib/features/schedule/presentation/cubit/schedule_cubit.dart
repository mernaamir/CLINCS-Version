import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/appointment_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/schedule_repository.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/cubit/schedule_state.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/appointment_actions.dart';

/// Schedule for the selected branch: a doctor, a date and its starts
/// (R66–R70). Kept while switching tabs; reloads when the branch changes.
class ScheduleCubit extends Cubit<ScheduleState> implements AppointmentActions {
  ScheduleCubit(
    this._schedule,
    this._appointments,
    this._clock, {
    this.canCloseWithoutBooking = true,
  }) : super(const ScheduleState());

  final ScheduleRepository _schedule;
  final AppointmentRepository _appointments;
  final Clock _clock;
  final bool canCloseWithoutBooking;
  int _loadRequest = 0;
  int _changeRequest = 0;

  /// The strip's length (R66).
  static const stripDays = 14;

  /// The last day the calendar offers, counted from today (R66).
  static const maxDays = 90;

  DateTime get today => dateOnly(_clock.now());

  Future<void> load(String? branchId) async {
    final request = ++_loadRequest;
    final same = branchId == state.branchId;
    if (!same) _changeRequest++;
    if (branchId == null) {
      emit(const ScheduleState());
      return;
    }
    emit(
      ScheduleState(
        branchId: branchId,
        doctors: same ? state.doctors : const [],
        doctorId: same ? state.doctorId : null,
        date: same ? state.date : today,
        busy: same && state.busy,
        revision: state.revision,
      ),
    );
    final doctors = await _schedule.doctors(branchId);
    if (!_isCurrent(request)) return;
    switch (doctors) {
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      case Ok(value: final list):
        final keep = list.any((d) => d.id == state.doctorId);
        final doctorId = keep ? state.doctorId : list.firstOrNull?.id;
        if (doctorId == null) {
          emit(
            ScheduleState(
              status: LoadStatus.ready,
              branchId: branchId,
              date: state.date,
              busy: state.busy,
              revision: state.revision,
            ),
          );
          return;
        }
        emit(state.copyWith(doctors: list, doctorId: doctorId));
        await _loadDays();
    }
  }

  Future<void> retry() => load(state.branchId);

  /// Silent reload after a change made elsewhere (Today).
  Future<void> refresh() async {
    if (state.status == LoadStatus.ready && state.doctorId != null) {
      await _loadDays(silent: true);
    }
  }

  /// The doctor picker closes and shows that doctor's starts (R67).
  Future<void> selectDoctor(String doctorId) async {
    if (doctorId == state.doctorId) return;
    emit(
      state.copyWith(doctorId: doctorId, strip: const [], clearPicked: true),
    );
    await _loadDays();
  }

  /// A day of the strip, or a date from the calendar (R66).
  Future<void> selectDate(DateTime date) async {
    if (state.branchId == null || state.doctorId == null) return;
    emit(state.copyWith(date: dateOnly(date)));
    if (state.day != null && state.status == LoadStatus.ready) return;
    await _loadDays(reuseStrip: state.strip.isNotEmpty);
  }

  Future<void> _loadDays({bool silent = false, bool reuseStrip = false}) async {
    final branchId = state.branchId;
    final doctorId = state.doctorId;
    if (branchId == null || doctorId == null) return;
    final request = ++_loadRequest;
    final date = state.date ?? today;
    if (!silent) emit(state.copyWith(status: LoadStatus.loading));
    final strip = reuseStrip
        ? Ok(state.strip)
        : await _schedule.days(branchId, doctorId, today, stripDays);
    if (!_isCurrent(request)) return;
    final picked = switch (strip) {
      Ok(:final value) when !value.any((day) => isSameDay(day.date, date)) =>
        await _schedule.days(branchId, doctorId, date, 1),
      _ => null,
    };
    if (!_isCurrent(request)) return;
    switch ((strip, picked)) {
      case (Err(:final failure), _) || (_, Err(:final failure)):
        if (!silent) {
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
        }
      case (Ok(value: final days), final Ok<List<DoctorDay>>? one):
        final sameDate = state.date == date;
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            strip: days,
            picked: sameDate ? one?.value.firstOrNull : null,
            clearPicked: sameDate && one == null,
          ),
        );
    }
  }

  bool _isCurrent(int request) => !isClosed && request == _loadRequest;

  /// Saved at once (R69). A `ConflictFailure` means the start was booked
  /// elsewhere first; the form keeps what was typed.
  Future<Failure?> bookPhone(PhoneBookingRequest request) async {
    if (request.branchId != state.branchId ||
        request.doctorId != state.doctorId) {
      return const ConflictFailure(code: 'schedule_changed');
    }
    return _change(() => _schedule.bookPhone(request));
  }

  /// «تسكير الوقت بدون حجز».
  Future<Failure?> closeSlot(DateTime at) =>
      _change(() => _schedule.closeSlot(state.branchId!, state.doctorId!, at));

  /// «فتح الوقت» on a closed start (R70).
  Future<Failure?> openClosedSlot(DateTime at, {String? blockId}) => _change(
    () => _schedule.openClosedSlot(
      state.branchId!,
      state.doctorId!,
      at,
      blockId: blockId,
    ),
  );

  @override
  Future<Failure?> cancel(String id, String reason) =>
      _change(() => _appointments.cancel(id, reason));

  @override
  Future<Failure?> openPhoneSlot(String id) =>
      _change(() => _appointments.openPhoneSlot(id));

  void reset() {
    _loadRequest++;
    _changeRequest++;
    emit(const ScheduleState());
  }

  Future<Failure?> _change(Future<Result<Object?>> Function() request) async {
    if (state.busy) return const ConflictFailure(code: 'booking_busy');
    final change = ++_changeRequest;
    emit(state.copyWith(busy: true));
    final result = await request();
    final failure = switch (result) {
      Ok() => null,
      Err(:final failure) => failure,
    };
    if (isClosed || change != _changeRequest) return failure;
    final reload =
        failure == null || (failure is ConflictFailure && failure.isSlotTaken);
    if (reload) await _loadDays(silent: true);
    if (!isClosed && change == _changeRequest) {
      emit(
        state.copyWith(
          busy: false,
          revision: state.revision + (reload ? 1 : 0),
        ),
      );
    }
    return failure;
  }
}
