import 'package:equatable/equatable.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';

/// [LoadStatus.loading] while sending; [LoadStatus.failure] keeps the
/// failure for the banner.
final class SignInState extends Equatable {
  const SignInState({
    this.status = LoadStatus.ready,
    this.emailMissing = false,
    this.passwordMissing = false,
    this.failure,
    this.account,
  });

  final LoadStatus status;
  final bool emailMissing;
  final bool passwordMissing;
  final Failure? failure;

  /// Set once the server accepts the sign-in.
  final ClinicAccount? account;

  /// Wrong email or password (canvas LoginFailed).
  bool get wrongCredentials => failure is UnauthorizedFailure;

  SignInState copyWith({
    LoadStatus? status,
    bool? emailMissing,
    bool? passwordMissing,
    Failure? Function()? failure,
    ClinicAccount? account,
  }) => SignInState(
    status: status ?? this.status,
    emailMissing: emailMissing ?? this.emailMissing,
    passwordMissing: passwordMissing ?? this.passwordMissing,
    failure: failure != null ? failure() : this.failure,
    account: account ?? this.account,
  );

  @override
  List<Object?> get props => [
    status,
    emailMissing,
    passwordMissing,
    failure,
    account,
  ];
}
