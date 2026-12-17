import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/domain/services/auth_validators.dart';

final class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = LoadStatus.ready,
    this.emailMissing = false,
    this.sent = false,
    this.resent = 0,
    this.failure,
  });

  final LoadStatus status;
  final bool emailMissing;

  /// The link went out; the page shows the "sent" panel.
  final bool sent;

  /// Counts "send again" successes, so each one shows its toast.
  final int resent;
  final Failure? failure;

  ForgotPasswordState copyWith({
    LoadStatus? status,
    bool? emailMissing,
    bool? sent,
    int? resent,
    Failure? Function()? failure,
  }) => ForgotPasswordState(
    status: status ?? this.status,
    emailMissing: emailMissing ?? this.emailMissing,
    sent: sent ?? this.sent,
    resent: resent ?? this.resent,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [status, emailMissing, sent, resent, failure];
}

/// Password reset link (R59, canvas ForgotPassword).
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._repository) : super(const ForgotPasswordState());

  final AuthRepository _repository;

  void emailEdited() =>
      emit(state.copyWith(emailMissing: false, failure: () => null));

  Future<void> send(String email) async {
    if (state.status == LoadStatus.loading) return;
    if (AuthValidators.isBlank(email)) {
      emit(state.copyWith(emailMissing: true));
      return;
    }
    emit(state.copyWith(status: LoadStatus.loading, failure: () => null));
    final again = state.sent;
    final result = await _repository.sendResetLink(email);
    if (isClosed) return;
    switch (result) {
      case Ok():
        emit(
          state.copyWith(
            status: LoadStatus.ready,
            sent: true,
            resent: again ? state.resent + 1 : state.resent,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(status: LoadStatus.failure, failure: () => failure),
        );
    }
  }
}
