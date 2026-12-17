import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/repositories/offer_repository.dart';
import 'package:urclinic_clinic_app/features/offers/domain/services/ad_check.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/cubit/ads_state.dart';

/// «اطلب إعلان» for the selected branch (canvas AdRequest, R50): the
/// request goes to the admin at once, as «جديد».
class AdsCubit extends Cubit<AdsState> {
  AdsCubit(this._repository, this._clock) : super(const AdsState());

  final OfferRepository _repository;
  final Clock _clock;
  var _load = 0;

  /// R50: the period starts tomorrow at the earliest.
  DateTime get tomorrow {
    final today = _clock.now();
    return DateTime(today.year, today.month, today.day + 1);
  }

  Future<void> load(String branchId) async {
    final load = ++_load;
    emit(AdsState(branchId: branchId));
    await _fetch(branchId, load);
  }

  Future<void> retry() async {
    final branchId = state.branchId;
    if (branchId != null) await load(branchId);
  }

  void setType(AdType type) => _edit(
    state.copyWith(type: type, clearImage: type == AdType.mostSearched),
    [AdField.type, AdField.image],
  );

  void setStart(DateTime date) =>
      _edit(state.copyWith(start: dateOnly(date)), [AdField.start]);

  void setWeeks(int weeks) =>
      _edit(state.copyWith(weeks: weeks), [AdField.duration]);

  void setEmail(String email) =>
      _edit(state.copyWith(email: email), [AdField.email]);

  void setPhone(String phone) => _edit(state.copyWith(phone: phone), [
    AdField.phone,
    if (state.gaps[AdField.email] == AdGap.contactRequired) AdField.email,
  ]);

  void setImage(ImageUpload image) {
    if (state.sending || state.type != AdType.banner) return;
    final gap = adImageGap(image);
    final gaps = {...state.gaps}..remove(AdField.image);
    emit(
      state.copyWith(
        image: gap == null ? image : null,
        clearImage: gap != null,
        gaps: {...gaps, AdField.image: ?gap},
      ),
    );
  }

  void _edit(AdsState next, List<AdField> fields) {
    if (state.sending) return;
    emit(
      next.copyWith(
        gaps: {...state.gaps}
          ..removeWhere((field, _) => fields.contains(field)),
      ),
    );
  }

  /// «طلب جديد»: an empty form again.
  void again() {
    if (state.sending) return;
    emit(
      AdsState(
        status: state.status,
        branchId: state.branchId,
        requests: state.requests,
        historyIncomplete: state.historyIncomplete,
        formRevision: state.formRevision + 1,
      ),
    );
  }

  /// «أرسل الطلب»: null once sent, or the failure.
  Future<Failure?> send() async {
    final branchId = state.branchId;
    if (branchId == null || state.sending || state.sent) {
      return const ConflictFailure();
    }
    final gaps = adGaps(
      type: state.type,
      start: state.start,
      tomorrow: tomorrow,
      weeks: state.weeks,
      email: state.email,
      phone: state.phone,
      image: state.image,
    );
    if (gaps.isNotEmpty) {
      emit(state.copyWith(gaps: gaps));
      return const ValidationFailure(code: 'ad_incomplete');
    }
    final load = _load;
    emit(state.copyWith(sending: true, gaps: const {}));
    final result = await _repository.requestAd(branchId, (
      type: state.type!,
      start: state.start!,
      weeks: state.weeks!,
      email: state.email.trim(),
      phone: state.phone.trim(),
      image: state.type == AdType.banner ? state.image : null,
    ));
    if (isClosed || _load != load) return const ConflictFailure();
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            sending: false,
            sent: true,
            requests: [
              value,
              ...state.requests.where((item) => item.id != value.id),
            ],
            clearImage: true,
            email: '',
            phone: '',
          ),
        );
        return null;
      case Err(:final failure):
        emit(
          state.copyWith(
            sending: false,
            gaps: failure is ValidationFailure
                ? _serverGaps(failure)
                : const {},
          ),
        );
        return failure;
    }
  }

  static Map<AdField, AdGap> _serverGaps(ValidationFailure failure) => {
    for (final field in AdField.values)
      if (failure.fieldCodes[field.name] case final codes?)
        field: field == AdField.image ? _imageServerGap(codes) : AdGap.invalid,
  };

  static AdGap _imageServerGap(List<String> codes) {
    for (final code in codes.map((code) => code.toLowerCase())) {
      if (code.contains('dimensions')) return AdGap.imageDimensions;
      if (code.contains('max') || code.contains('size')) return AdGap.imageSize;
      if (code.contains('required')) return AdGap.required;
    }
    return AdGap.imageFormat;
  }

  Future<void> _fetch(String branchId, int load) async {
    final result = await _repository.adRequests(branchId);
    if (isClosed || _load != load) return;
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            requests: value.requests,
            historyIncomplete: value.incomplete,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }
}
