import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/domain/services/auth_validators.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/sign_in/cubit/sign_in_state.dart';

export 'sign_in_state.dart';

/// Sign-in form (canvas Main, LoginErrors, LoginFailed; R59). Checks run on
/// "Log in" only; editing a field clears its error and the banner.
class SignInCubit extends Cubit<SignInState> {
  SignInCubit(this._repository) : super(const SignInState());

  final AuthRepository _repository;

  void emailEdited() => emit(
    state.copyWith(
      emailMissing: false,
      failure: () => null,
      status: state.status == LoadStatus.loading ? null : LoadStatus.ready,
    ),
  );

  void passwordEdited() => emit(
    state.copyWith(
      passwordMissing: false,
      failure: () => null,
      status: state.status == LoadStatus.loading ? null : LoadStatus.ready,
    ),
  );

  Future<void> submit({required String email, required String password}) async {
    // The button sends once; repeated taps wait (SH-05).
    if (state.status == LoadStatus.loading) return;
    final emailMissing = AuthValidators.isBlank(email);
    final passwordMissing = password.isEmpty;
    if (emailMissing || passwordMissing) {
      emit(
        state.copyWith(
          emailMissing: emailMissing,
          passwordMissing: passwordMissing,
          failure: () => null,
          status: LoadStatus.ready,
        ),
      );
      return;
    }
    emit(state.copyWith(status: LoadStatus.loading, failure: () => null));
    final result = await _repository.signIn(email: email, password: password);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: LoadStatus.ready, account: value));
      case Err(:final failure):
        emit(
          state.copyWith(status: LoadStatus.failure, failure: () => failure),
        );
    }
  }
}
