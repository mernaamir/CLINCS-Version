import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/offers/data/datasources/offer_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/domain/services/offer_check.dart';

/// Mock offers and ad requests from `assets/mock/offers.json`, kept in
/// memory per branch. The server checks what the form checks.
final class FakeOfferDataSource implements OfferRemoteDataSource {
  FakeOfferDataSource({
    required Clock clock,
    AssetBundle? bundle,
    this.latency = const Duration(milliseconds: 500),
  }) : _clock = clock,
       _bundle = bundle ?? rootBundle;

  static const asset = 'assets/mock/offers.json';

  final Clock _clock;
  final AssetBundle _bundle;
  final Duration latency;

  Map<String, List<Offer>>? _offers;
  final Map<String, List<AdRequest>> _ads = {};
  var _next = 0;

  Future<Map<String, List<Offer>>> _load() async {
    final loaded = _offers;
    if (loaded != null) return loaded;
    final json =
        jsonDecode(await _bundle.loadString(asset)) as Map<String, Object?>;
    final branches = json['branches']! as Map<String, Object?>;
    final offers = <String, List<Offer>>{};
    for (final MapEntry(:key, :value) in branches.entries) {
      final branch = value! as Map<String, Object?>;
      offers[key] = [for (final o in _list(branch['offers'])) _offer(o)];
      _ads[key] = [for (final a in _list(branch['ads'])) _ad(a)];
    }
    return _offers = offers;
  }

  Future<List<Offer>> _branch(String branchId) async {
    final offers = await _load();
    await Future<void>.delayed(latency);
    return offers[branchId] ??= [];
  }

  @override
  Future<List<Offer>> offers(String branchId, {bool refresh = false}) async =>
      List.unmodifiable(await _branch(branchId));

  @override
  Future<Offer> save(String branchId, Offer offer) async {
    final offers = await _branch(branchId);
    final gaps = offerGaps(
      percent: offer.percent,
      other: offer.isOther,
      specialityId: offer.specialityId,
      serviceIds: offer.serviceIds,
      text: offer.text ?? '',
      from: offer.from,
      to: offer.to,
    );
    if (gaps.isNotEmpty) {
      throw ApiException(
        statusCode: 422,
        code: 'offer_invalid',
        fieldCodes: {
          for (final e in gaps.entries) e.key: [e.value],
        },
      );
    }
    final index = offers.indexWhere((o) => o.id == offer.id);
    final saved = Offer(
      id: offer.id.isEmpty ? 'o-new-${++_next}' : offer.id,
      percent: offer.percent,
      specialityId: offer.specialityId,
      serviceIds: offer.serviceIds,
      text: offer.text?.trim(),
      from: offer.from,
      to: offer.to,
      paused: offer.paused,
      booked: index < 0 ? 0 : offers[index].booked,
    );
    if (index < 0) {
      offers.insert(0, saved);
    } else {
      offers[index] = saved;
    }
    return saved;
  }

  @override
  Future<Offer> setPaused(
    String branchId,
    String offerId, {
    required bool paused,
  }) async {
    final offers = await _branch(branchId);
    final index = _index(offers, offerId);
    return offers[index] = offers[index].copyWith(paused: paused);
  }

  @override
  Future<void> delete(String branchId, String offerId) async {
    final offers = await _branch(branchId);
    offers.removeAt(_index(offers, offerId));
  }

  @override
  Future<AdHistory> adRequests(String branchId) async {
    await _branch(branchId);
    return AdHistory(requests: List.unmodifiable(_ads[branchId] ??= []));
  }

  @override
  Future<AdRequest> requestAd(String branchId, AdSubmission submission) async {
    await _branch(branchId);
    final (:type, :start, :weeks, email: _, phone: _, image: _) = submission;
    final tomorrow = dateOnly(_clock.now()).add(const Duration(days: 1));
    if (start.isBefore(tomorrow)) {
      throw const ApiException(
        statusCode: 422,
        code: 'ad_invalid',
        fieldCodes: {
          'start': ['too_soon'],
        },
      );
    }
    if (weeks < 1 || weeks > AdRequest.maxWeeks) {
      throw const ApiException(
        statusCode: 422,
        code: 'ad_invalid',
        fieldCodes: {
          'weeks': ['range'],
        },
      );
    }
    final request = AdRequest(
      id: 'ad-new-${++_next}',
      type: type,
      start: dateOnly(start),
      weeks: weeks,
    );
    (_ads[branchId] ??= []).insert(0, request);
    return request;
  }

  int _index(List<Offer> offers, String offerId) {
    final index = offers.indexWhere((o) => o.id == offerId);
    if (index < 0) {
      throw const ApiException(statusCode: 404, code: 'offer_not_found');
    }
    return index;
  }

  static List<Map<String, Object?>> _list(Object? value) => [
    for (final item in (value as List<Object?>?) ?? const [])
      item! as Map<String, Object?>,
  ];

  static DateTime _date(Object? value) => DateTime.parse(value! as String);

  static DateTime? _maybeDate(Object? value) =>
      value == null ? null : _date(value);

  static Offer _offer(Map<String, Object?> o) => Offer(
    id: o['id']! as String,
    percent: o['percent']! as int,
    specialityId: o['speciality'] as String?,
    serviceIds: [
      for (final s in (o['services'] as List<Object?>?) ?? const [])
        s! as String,
    ],
    text: o['text'] as String?,
    from: _date(o['from']),
    to: _date(o['to']),
    paused: o['paused'] as bool? ?? false,
    booked: o['booked'] as int? ?? 0,
  );

  static AdRequest _ad(Map<String, Object?> a) => AdRequest(
    id: a['id']! as String,
    type: a['type'] == 'banner' ? AdType.banner : AdType.mostSearched,
    start: _date(a['start']),
    weeks: a['weeks']! as int,
    status: switch (a['status']) {
      'booked' => AdStatus.booked,
      'not_booked' => AdStatus.declined,
      _ => AdStatus.pending,
    },
    bookedFrom: _maybeDate(a['booked_from']),
    bookedTo: _maybeDate(a['booked_to']),
    message: a['message'] as String?,
  );
}
