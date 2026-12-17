import 'package:urclinic_clinic_app/core/network/clinic_api.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/notification_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/entities/clinic_notification.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

final class BootstrapNotificationDataSource
    implements NotificationRemoteDataSource {
  const BootstrapNotificationDataSource(this._workspace, this._api);

  final WorkspaceRemoteDataSource _workspace;
  final ClinicApi _api;

  @override
  Future<List<ClinicNotification>> load() async {
    final workspace = await _workspace.load();
    return [
      for (final appointment in workspace.appointments)
        if (workspace.newBookings.contains(appointment.id))
          ClinicNotification(
            id: appointment.id,
            branchId: appointment.branchId,
            kind: NotificationKind.booking,
            at: appointment.at,
            appointment: NotificationAppointment(
              number: appointment.number ?? int.parse(appointment.id),
              at: appointment.at,
              patientName: appointment.patientName,
              phone: appointment.phone,
              // Arabic, as before the names became bilingual.
              doctorName: appointment.doctorName.ar,
              speciality: appointment.speciality.ar,
            ),
          ),
    ];
  }

  @override
  Future<void> markRead(String id) async {
    await _api.request<void>('/appointments/$id/seen', method: 'POST');
  }
}
