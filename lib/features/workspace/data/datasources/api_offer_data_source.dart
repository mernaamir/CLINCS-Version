import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/network/image_multipart.dart';
import 'package:urclinic_clinic_app/features/offers/data/datasources/offer_remote_data_source.dart';
import 'package:urclinic_clinic_app/features/offers/data/models/ad_request_model.dart';
import 'package:urclinic_clinic_app/features/offers/data/models/offer_model.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/domain/services/offer_check.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

final class ApiOfferDataSource implements OfferRemoteDataSource {
  const ApiOfferDataSource(this._workspace, this._writer);

  final WorkspaceRemoteDataSource _workspace;
  final BranchWriter _writer;

  @override
  Future<List<Offer>> offers(String branchId, {bool refresh = false}) async =>
      (await _workspace.load(refresh: refresh)).offers[branchId] ?? const [];

  @override
  Future<Offer> save(String branchId, Offer offer) async {
    final creating = offer.id.isEmpty;
    final existing = creating ? null : await _offer(branchId, offer.id);
    final path = '/branches/$branchId/offers';
    final Map<String, Object?> response;
    try {
      response = await _writer.send(
        branchId,
        creating ? path : '$path/${offer.id}',
        method: creating ? 'POST' : 'PUT',
        data: OfferModel.toApi(offer),
      );
    } on ApiException catch (error) {
      if (error.statusCode != 422) rethrow;
      throw _offerValidation(error);
    }
    final id = response['id'];
    if (creating && (id is! int || id <= 0)) {
      _workspace.invalidate();
      throw const FormatException('Missing saved offer ID');
    }
    final saved = offer.copyWith(
      id: creating ? id.toString() : offer.id,
      booked: existing?.booked,
      paused: existing?.paused,
    );
    _putOffer(branchId, saved);
    return saved;
  }

  @override
  Future<Offer> setPaused(
    String branchId,
    String offerId, {
    required bool paused,
  }) async {
    final current = await _offer(branchId, offerId);
    await _writer.send(
      branchId,
      '/branches/$branchId/offers/$offerId',
      method: 'PUT',
      data: {'paused': paused},
    );
    final saved = current.copyWith(paused: paused);
    _putOffer(branchId, saved);
    return saved;
  }

  @override
  Future<void> delete(String branchId, String offerId) async {
    await _writer.send(
      branchId,
      '/branches/$branchId/offers/$offerId',
      method: 'DELETE',
    );
    _workspace.updateOffers(
      branchId,
      (items) => items.where((offer) => offer.id != offerId).toList(),
    );
  }

  Future<Offer> _offer(String branchId, String offerId) async =>
      (await offers(
        branchId,
      )).where((offer) => offer.id == offerId).firstOrNull ??
      (throw const ApiException(statusCode: 404));

  void _putOffer(String branchId, Offer offer) => _workspace.updateOffers(
    branchId,
    (items) => [
      if (!items.any((item) => item.id == offer.id)) offer,
      for (final item in items) item.id == offer.id ? offer : item,
    ],
  );

  static ApiException _offerValidation(ApiException error) {
    const fields = {
      'discount': OfferField.percent,
      'specialityId': OfferField.speciality,
      'serviceIds': OfferField.services,
      'text': OfferField.text,
      'from': OfferField.from,
      'to': OfferField.to,
    };
    return ApiException(
      statusCode: error.statusCode,
      code: error.code,
      message: error.message,
      fieldCodes: {
        for (final entry in error.fieldCodes.entries)
          ?fields[entry.key.split('.').first]: entry.value,
      },
    );
  }

  @override
  Future<AdHistory> adRequests(String branchId) =>
      _workspace.adHistory(branchId);

  @override
  Future<AdRequest> requestAd(String branchId, AdSubmission submission) async {
    final image = submission.image;
    final Map<String, Object?> response;
    try {
      response = await _writer.send(
        branchId,
        '/branches/$branchId/ad-requests',
        method: 'POST',
        data: AdRequestModel.toApi(submission),
        image: image == null ? null : imageMultipart(image),
        multipart: true,
      );
    } on ApiException catch (error) {
      if (error.statusCode != 422) rethrow;
      throw AdRequestModel.validation(error);
    }
    // The receipt has an ID, without the next branch revision.
    _workspace.invalidate();
    if (response case {'id': final int id} when id > 0) {
      final request = AdRequest(
        id: id.toString(),
        type: submission.type,
        start: submission.start,
        weeks: submission.weeks,
      );
      _workspace.recordAdReceipt(branchId, request);
      return request;
    }
    throw const FormatException('Missing advertising request ID');
  }
}
