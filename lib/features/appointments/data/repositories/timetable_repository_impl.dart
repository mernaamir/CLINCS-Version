import 'package:urclinic_clinic_app/core/result/guard.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/timetable_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/timetable.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/timetable_repository.dart';

final class TimetableRepositoryImpl implements TimetableRepository {
  const TimetableRepositoryImpl(this._remote);

  final TimetableRemoteDataSource _remote;

  @override
  Future<Result<Timetable>> day(
    String branchId,
    DateTime date, {
    bool refresh = false,
  }) => guard(() => _remote.day(branchId, date, refresh: refresh));

  @override
  Future<Result<List<Appointment>>> range(
    String branchId,
    DateTime from,
    DateTime to, {
    bool refresh = false,
  }) => guard(() => _remote.range(branchId, from, to, refresh: refresh));
}
