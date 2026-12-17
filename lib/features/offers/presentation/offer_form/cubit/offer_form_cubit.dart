import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/domain/repositories/offer_repository.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/cubit/offer_form_state.dart';

/// «عرض جديد» or editing one (canvas OfferForm, R31, R32).
class OfferFormCubit extends Cubit<OfferFormState> {
  OfferFormCubit(this._repository, {required this.branchId, Offer? offer})
    : super(
        offer == null
            ? const OfferFormState()
            : OfferFormState(
                offerId: offer.id,
                percent: '${offer.percent}',
                other: offer.isOther,
                specialityId: offer.specialityId,
                serviceIds: offer.serviceIds,
                text: offer.text ?? '',
                from: offer.from,
                to: offer.to,
                paused: offer.paused,
              ),
      );

  final OfferRepository _repository;
  final String branchId;

  /// U+0660, Arabic-Indic zero.
  static const _arabicZero = 0x0660;

  /// Any digits the keyboard gives, kept Latin.
  void setPercent(String value) {
    final latin = String.fromCharCodes([
      for (final c in value.runes)
        c >= _arabicZero && c <= _arabicZero + 9 ? 0x30 + c - _arabicZero : c,
    ]);
    emit(state.copyWith(percent: latin.trim()));
  }

  /// R32: the services belong to the speciality, so another one clears
  /// them.
  void setSpeciality(String id) {
    if (id == state.specialityId && !state.other) return;
    emit(state.copyWith(specialityId: id, other: false, serviceIds: const []));
  }

  void setOther() => emit(
    state.copyWith(other: true, clearSpeciality: true, serviceIds: const []),
  );

  void toggleService(String id) {
    final ids = [...state.serviceIds];
    if (!ids.remove(id)) ids.add(id);
    emit(state.copyWith(serviceIds: ids));
  }

  void setText(String value) => emit(state.copyWith(text: value));

  void setFrom(DateTime date) => emit(state.copyWith(from: date));

  void setTo(DateTime date) => emit(state.copyWith(to: date));

  /// The saved offer, or null: the fields are marked, or [state] keeps
  /// the failure.
  Future<Offer?> save() async {
    if (state.saving) return null;
    if (state.gaps.isNotEmpty) {
      emit(state.copyWith(showErrors: true));
      return null;
    }
    emit(state.copyWith(saving: true));
    final s = state;
    final result = await _repository.save(
      branchId,
      Offer(
        id: s.offerId,
        percent: s.percentValue!,
        specialityId: s.other ? null : s.specialityId,
        serviceIds: s.other ? const [] : s.serviceIds,
        text: s.other ? s.text.trim() : null,
        from: s.from!,
        to: s.to!,
        paused: s.paused,
      ),
    );
    if (isClosed) return null;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(saving: false));
        return value;
      case Err(:final failure):
        emit(
          state.copyWith(
            saving: false,
            showErrors: failure is ValidationFailure,
            failure: failure,
          ),
        );
        return null;
    }
  }
}
