import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/notifications/data/datasources/notification_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/entities/clinic_notification.dart';

/// Mock notifications from `assets/mock/notifications.json`. Times are
/// stored relative to now, so the list always reads as fresh.
///
/// ASSUMPTION(api): field names and values are ours; the backend contract
/// does not exist yet (docs/api/notifications.md).
final class FakeNotificationDataSource implements NotificationRemoteDataSource {
  FakeNotificationDataSource({
    required Clock clock,
    AssetBundle? bundle,
    this.latency = const Duration(milliseconds: 600),
  }) : _clock = clock,
       _bundle = bundle ?? rootBundle;

  static const asset = 'assets/mock/notifications.json';

  final Clock _clock;
  final AssetBundle _bundle;
  final Duration latency;

  List<ClinicNotification>? _items;

  @override
  Future<List<ClinicNotification>> load() async {
    _items ??= _parse(await _bundle.loadString(asset));
    await Future<void>.delayed(latency);
    return _items!;
  }

  @override
  Future<void> markRead(String id) async {
    final items = _items;
    if (items == null) return;
    _items = [for (final n in items) n.id == id ? n.markedRead() : n];
  }

  List<ClinicNotification> _parse(String raw) {
    final now = _clock.now();
    final today = dateOnly(now);
    DateTime day(Object? offset) =>
        today.add(Duration(days: (offset as int?) ?? 0));
    DateTime at(Map<String, Object?> json, String prefix) {
      final (h, m) = _clockTime(json['${prefix}_time']! as String);
      final d = day(json['${prefix}_day']);
      return DateTime(d.year, d.month, d.day, h, m);
    }

    final json = jsonDecode(raw) as Map<String, Object?>;
    final items = [
      for (final entry in json['notifications']! as List<Object?>)
        _notification(entry! as Map<String, Object?>, now, at, day),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return items;
  }

  ClinicNotification _notification(
    Map<String, Object?> json,
    DateTime now,
    DateTime Function(Map<String, Object?>, String) at,
    DateTime Function(Object?) day,
  ) {
    final minutesAgo = json['minutes_ago'] as int?;
    final appointment = json['appointment'] as Map<String, Object?>?;
    return ClinicNotification(
      id: json['id']! as String,
      branchId: json['branch_id']! as String,
      kind: NotificationKind.values.byName(json['kind']! as String),
      at: minutesAgo != null
          ? now.subtract(Duration(minutes: minutesAgo))
          : at(json, 'received'),
      read: json['read'] as bool? ?? false,
      emergencyNumber: json['emergency_number'] as int?,
      patientName: json['patient_name'] as String?,
      adFrom: json.containsKey('ad_from_day') ? day(json['ad_from_day']) : null,
      adTo: json.containsKey('ad_to_day') ? day(json['ad_to_day']) : null,
      appointment: appointment == null
          ? null
          : NotificationAppointment(
              number: appointment['number']! as int,
              at: at(appointment, 'at'),
              patientName: appointment['patient_name'] as String?,
              holderName: appointment['holder_name'] as String?,
              holderRelation: appointment['holder_relation'] as String?,
              phone: appointment['phone'] as String?,
              doctorName: appointment['doctor_name'] as String?,
              speciality: appointment['speciality'] as String?,
            ),
    );
  }

  static (int, int) _clockTime(String hhmm) {
    final parts = hhmm.split(':');
    return (int.parse(parts[0]), int.parse(parts[1]));
  }
}
