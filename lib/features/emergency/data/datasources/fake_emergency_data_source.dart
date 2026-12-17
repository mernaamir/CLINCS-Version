import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/emergency/data/datasources/emergency_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/emergency/domain/entities/emergency_request.dart';

/// Today's emergency requests from `assets/mock/emergencies.json`, sent
/// `minutes_ago` before now. Changes stay in memory.
///
/// ASSUMPTION(api): field names and values are ours; the backend contract
/// does not exist yet (docs/api/emergency.md).
final class FakeEmergencyDataSource implements EmergencyRemoteDataSource {
  FakeEmergencyDataSource({
    required Clock clock,
    AssetBundle? bundle,
    this.latency = const Duration(milliseconds: 600),
  }) : _clock = clock,
       _bundle = bundle ?? rootBundle;

  static const asset = 'assets/mock/emergencies.json';

  final Clock _clock;
  final AssetBundle _bundle;
  final Duration latency;

  List<EmergencyRequest>? _items;

  Future<List<EmergencyRequest>> _load() async {
    if (_items != null) return _items!;
    final now = _clock.now();
    final json =
        jsonDecode(await _bundle.loadString(asset)) as Map<String, Object?>;
    return _items = [
      for (final raw in json['requests']! as List<Object?>)
        _request(raw! as Map<String, Object?>, now),
    ]..sort((a, b) => b.at.compareTo(a.at));
  }

  static EmergencyRequest _request(Map<String, Object?> json, DateTime now) =>
      EmergencyRequest(
        id: json['id']! as String,
        number: json['number']! as int,
        branchId: json['branch_id']! as String,
        at: now.subtract(Duration(minutes: json['minutes_ago']! as int)),
        status: switch (json['status']) {
          'arrived' => EmergencyStatus.arrived,
          'not_arrived' => EmergencyStatus.notArrived,
          _ => EmergencyStatus.newRequest,
        },
        patientName: json['patient_name']! as String,
        holderName: json['holder_name'] as String?,
        holderRelation: json['holder_relation'] as String?,
        phone: json['phone'] as String?,
      );

  @override
  Future<List<EmergencyRequest>> today(String branchId) async {
    final items = await _load();
    await Future<void>.delayed(latency);
    final today = _clock.now();
    return [
      for (final r in items)
        if (r.branchId == branchId && isSameDay(r.at, today)) r,
    ];
  }

  @override
  Future<EmergencyRequest> setStatus(String id, EmergencyStatus status) async {
    final items = await _load();
    await Future<void>.delayed(latency);
    final index = items.indexWhere((r) => r.id == id);
    if (index < 0) {
      throw const ApiException(statusCode: 404, code: 'request_not_found');
    }
    final updated = items[index].copyWith(status: status);
    _items = [...items]..[index] = updated;
    return updated;
  }
}
