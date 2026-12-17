import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/appointment.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/workspace/domain/clinic_workspace.dart';

/// Availability in the published snapshot, as defined by Q-40 and Q-41.
final class SlotAvailability {
  SlotAvailability(
    ClinicWorkspace workspace,
    String branchId,
    Iterable<Appointment> appointments,
  ) {
    final branch = workspace.clinic.branches
        .where((branch) => branch.id == branchId)
        .firstOrNull;
    _published =
        branch?.lifecycle == BranchLifecycle.published &&
        branch?.hasChanges == false;

    for (final appointment in appointments) {
      if (appointment.doctorId == null &&
          appointment.status != AppointmentStatus.cancelled) {
        _incomplete.add((null, dateOnly(appointment.at)));
      }
    }
    for (final block in workspace.blocked) {
      if (block.branchId != branchId) continue;
      final doctorId = block.doctorId;
      if (doctorId == null || block.at == null) {
        _incomplete.add((doctorId, block.date));
      } else {
        (_blocks[(doctorId, block.date)] ??= []).add(block);
      }
    }
  }

  late final bool _published;
  final _incomplete = <(String?, DateTime)>{};
  final _blocks = <(String, DateTime), List<BlockedStart>>{};

  bool knownOn(String doctorId, DateTime date) =>
      _published &&
      !_incomplete.contains((null, date)) &&
      !_incomplete.contains((doctorId, date));

  Iterable<BlockedStart> blocksOn(String doctorId, DateTime date) =>
      _blocks[(doctorId, date)] ?? const [];

  static Slot? start({
    required DateTime at,
    required DateTime now,
    required int capacity,
    required int bookings,
    required int blocks,
    required bool known,
  }) {
    final used = bookings + blocks;
    if (!at.isAfter(now)) {
      return used == 0 ? Slot(at: at, kind: SlotKind.past) : null;
    }
    if (!known) return Slot(at: at, kind: SlotKind.unverified);
    final remaining = capacity - used;
    return remaining > 0
        ? Slot(at: at, kind: SlotKind.free, remainingCapacity: remaining)
        : null;
  }
}
