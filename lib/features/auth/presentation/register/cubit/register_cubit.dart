import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/domain/services/auth_validators.dart';

/// What is wrong with the email field, if anything (canvas Register).
enum EmailProblem { missing, invalid }

final class RegisterState extends Equatable {
  const RegisterState({
    this.status = LoadStatus.ready,
    this.nameMissing = false,
    this.emailProblem,
    this.passwordMissing = false,
    this.failure,
    this.account,
  });

  final LoadStatus status;
  final bool nameMissing;
  final EmailProblem? emailProblem;
  final bool passwordMissing;
  final Failure? failure;

  /// The pending account once the request is sent.
  final ClinicAccount? account;

  RegisterState copyWith({
    LoadStatus? status,
    bool? nameMissing,
    EmailProblem? Function()? emailProblem,
    bool? passwordMissing,
    Failure? Function()? failure,
    ClinicAccount? account,
  }) => RegisterState(
    status: status ?? this.status,
    nameMissing: nameMissing ?? this.nameMissing,
    emailProblem: emailProblem != null ? emailProblem() : this.emailProblem,
    passwordMissing: passwordMissing ?? this.passwordMissing,
    failure: failure != null ? failure() : this.failure,
    account: account ?? this.account,
  );

  @override
  List<Object?> get props => [
    status,
    nameMissing,
    emailProblem,
    passwordMissing,
    failure,
    account,
  ];
}

/// Clinic registration: name, email, password, nothing else (R36,
/// CM-ACC-04). Checks run on send; editing a field clears its error.
class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._repository) : super(const RegisterState());

  final AuthRepository _repository;

  void nameEdited() =>
      emit(state.copyWith(nameMissing: false, failure: () => null));

  void emailEdited() =>
      emit(state.copyWith(emailProblem: () => null, failure: () => null));

  void passwordEdited() =>
      emit(state.copyWith(passwordMissing: false, failure: () => null));

  Future<void> submit({
    required String clinicName,
    required String email,
    required String password,
  }) async {
    if (state.status == LoadStatus.loading) return;
    final nameMissing = AuthValidators.isBlank(clinicName);
    final emailProblem = AuthValidators.isBlank(email)
        ? EmailProblem.missing
        : AuthValidators.isEmail(email)
        ? null
        : EmailProblem.invalid;
    final passwordMissing = password.isEmpty;
    if (nameMissing || emailProblem != null || passwordMissing) {
      emit(
        state.copyWith(
          nameMissing: nameMissing,
          emailProblem: () => emailProblem,
          passwordMissing: passwordMissing,
          failure: () => null,
          status: LoadStatus.ready,
        ),
      );
      return;
    }
    emit(state.copyWith(status: LoadStatus.loading, failure: () => null));
    final result = await _repository.register(
      clinicName: clinicName,
      email: email,
      password: password,
    );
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
