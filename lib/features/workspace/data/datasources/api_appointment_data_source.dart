import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/network/clinic_api.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/appointment_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/models/appointment_model.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

/// Today's appointments from the `/bootstrap` snapshot, and the changes the
/// clinic makes to them (docs/api/appointments.md). Each change is written
/// back to the snapshot, so every view sees it.
final class ApiAppointmentDataSource implements AppointmentRemoteDataSource {
  const ApiAppointmentDataSource(this._api, this._workspace, this._clock);

  final ClinicApi _api;
  final WorkspaceRemoteDataSource _workspace;
  final Clock _clock;

  @override
  Future<DaySchedule> today(String branchId, {bool refresh = false}) async {
    final workspace = await _workspace.load(refresh: refresh);
    final now = _clock.now();
    // ASSUMPTION(api): Q-10, the snapshot holds every appointment of today.
    return DaySchedule(
      appointments: workspace.appointmentsOf(branchId, now, now),
      closedSlots: workspace.closedTimesOn(branchId, now),
    );
  }

  @override
  Future<Appointment> setAttendance(String id, AppointmentStatus status) async {
    final credential = _workspace.credential;
    final current = await _workspace.appointment(id);
    final response = await _api.request<Map<String, Object?>>(
      '/appointments/$id/attendance',
      method: 'PUT',
      data: {
        'updatedAt': current.version,
        'status': AppointmentModel.statusValue(status),
      },
    );
    // ASSUMPTION(api): Q-8, the saved status is the one sent.
    final updated = switch (response) {
      {'updatedAt': final String version} => current.copyWith(
        status: status,
        version: version,
      ),
      _ => throw const FormatException('Invalid attendance response'),
    };
    if (identical(credential, _workspace.credential)) {
      _workspace.recordAttendanceWrite(current, updated);
    }
    return updated;
  }

  @override
  Future<Appointment> cancel(String id, String reason) async {
    final current = await _workspace.appointment(id);
    await _api.request<void>(
      '/appointments/cancel',
      method: 'POST',
      data: {
        'ids': [int.parse(id)],
        'reason': reason,
      },
    );
    // ASSUMPTION(api): Q-9, the answer is empty; the reason is the one sent.
    final cancelled = current.copyWith(
      status: AppointmentStatus.cancelled,
      cancelReason: reason,
    );
    _workspace.replaceAppointment(cancelled);
    return cancelled;
  }

  @override
  Future<void> openPhoneSlot(String id) async {
    final bookingId = AppointmentModel.phoneBookingId(id);
    if (bookingId == null) throw const ApiException(statusCode: 404);
    final workspace = await _workspace.load();
    if (!workspace.phoneBookings.any((booking) => booking.id == id)) {
      throw const ApiException(statusCode: 404);
    }
    await _api.request<void>('/phone-bookings/$bookingId', method: 'DELETE');
    _workspace.removePhoneBooking(id);
  }
}
