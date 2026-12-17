import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:urclinic_clinic_app/features/auth/domain/services/auth_validators.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/settings/domain/services/settings_check.dart';

final class SettingsState extends Equatable {
  const SettingsState({
    this.changingPassword = false,
    this.changingEmail = false,
    this.gaps = const {},
    this.emailGaps = const {},
    this.updatedAccount,
    this.savingName = false,
    this.nameErrors = const {},
    this.changed = 0,
  });

  final bool changingPassword;
  final bool changingEmail;
  final Map<String, String> emailGaps;
  final ClinicAccount? updatedAccount;
  final bool savingName;
  final Map<String, String> nameErrors;

  /// The password fields that fail, field → [SettingsGap].
  final Map<String, String> gaps;

  /// Counts the passwords changed, so the page can clear its fields.
  final int changed;

  @override
  List<Object?> get props => [
    changingPassword,
    changingEmail,
    gaps,
    emailGaps,
    changed,
    updatedAccount,
    savingName,
    nameErrors,
  ];

  SettingsState copyWith({
    bool? changingPassword,
    bool? changingEmail,
    Map<String, String>? gaps,
    Map<String, String>? emailGaps,
    int? changed,
    ClinicAccount? updatedAccount,
    bool? savingName,
    Map<String, String>? nameErrors,
  }) => SettingsState(
    changingPassword: changingPassword ?? this.changingPassword,
    changingEmail: changingEmail ?? this.changingEmail,
    gaps: gaps ?? this.gaps,
    emailGaps: emailGaps ?? this.emailGaps,
    changed: changed ?? this.changed,
    updatedAccount: updatedAccount ?? this.updatedAccount,
    savingName: savingName ?? this.savingName,
    nameErrors: nameErrors ?? this.nameErrors,
  );
}

/// «تغيير كلمة المرور» (R35). The clinic's name and the requests go
/// through the branch cubit, which every header reads.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._auth) : super(const SettingsState());

  final AuthRepository _auth;

  Future<Failure?> renameClinic(
    String ar,
    String en, {
    required Future<Failure?> Function(LocalizedName) rename,
  }) async {
    if (state.savingName) return const ConflictFailure();
    final errors = nameGaps(ar, en);
    if (errors.isNotEmpty) {
      emit(state.copyWith(nameErrors: errors));
      return const ValidationFailure(code: 'settings_name_invalid');
    }
    emit(state.copyWith(savingName: true, nameErrors: const {}));
    final failure = await rename(LocalizedName(ar: ar.trim(), en: en.trim()));
    if (!isClosed) emit(state.copyWith(savingName: false));
    return failure;
  }

  void editClinicName(String field) {
    if (!state.nameErrors.containsKey(field)) return;
    emit(state.copyWith(nameErrors: {...state.nameErrors}..remove(field)));
  }

  /// Null once changed. A form that can't be sent marks its fields and
  /// returns a [ValidationFailure] without calling the server.
  Future<Failure?> changePassword({
    required String current,
    required String next,
    required String confirm,
  }) async {
    if (state.changingPassword || state.changingEmail) {
      return const ConflictFailure();
    }
    final gaps = passwordGaps(current: current, next: next, confirm: confirm);
    if (gaps.isNotEmpty) {
      emit(state.copyWith(gaps: gaps));
      return const ValidationFailure(code: 'settings_invalid');
    }
    emit(state.copyWith(changingPassword: true, gaps: const {}));
    final result = await _auth.changePassword(current: current, next: next);
    if (isClosed) return const UnauthorizedFailure();
    switch (result) {
      case Ok():
        emit(
          state.copyWith(changingPassword: false, changed: state.changed + 1),
        );
        return null;
      case Err(:final failure):
        final gaps = failure is ValidationFailure
            ? _passwordServerGaps(failure)
            : const <String, String>{};
        emit(state.copyWith(changingPassword: false, gaps: gaps));
        return failure;
    }
  }

  Future<Result<ClinicAccount>> changeEmail({
    required String email,
    required String current,
  }) async {
    if (state.changingEmail || state.changingPassword) {
      return const Err(ConflictFailure());
    }
    final gaps = {
      if (AuthValidators.isBlank(email))
        SettingsField.email: SettingsGap.required
      else if (!AuthValidators.isEmail(email))
        SettingsField.email: SettingsGap.invalid,
      if (current.isEmpty) SettingsField.current: SettingsGap.required,
    };
    if (gaps.isNotEmpty) {
      emit(state.copyWith(emailGaps: gaps));
      return const Err(ValidationFailure(code: 'settings_invalid'));
    }
    emit(state.copyWith(changingEmail: true, emailGaps: const {}));
    final result = await _auth.changeEmail(
      email: email.trim(),
      current: current,
    );
    if (isClosed) return const Err(UnauthorizedFailure());
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(changingEmail: false, updatedAccount: value));
      case Err(:final failure):
        emit(
          state.copyWith(
            changingEmail: false,
            emailGaps: failure is ValidationFailure
                ? _emailServerGaps(failure)
                : const {},
          ),
        );
    }
    return result;
  }

  void resetEmailForm() => emit(state.copyWith(emailGaps: const {}));

  void editEmailField(String field) {
    if (!state.emailGaps.containsKey(field)) return;
    emit(state.copyWith(emailGaps: {...state.emailGaps}..remove(field)));
  }

  static Map<String, String> _emailServerGaps(ValidationFailure failure) => {
    if ((failure.code ?? failure.serverMessage) == 'email_taken' ||
        failure.fieldCodes['email']?.contains('email_taken') == true)
      SettingsField.email: SettingsGap.taken
    else if (failure.fieldCodes.containsKey('email'))
      SettingsField.email: SettingsGap.invalid,
    if (_isIncorrectPassword(failure))
      SettingsField.current: SettingsGap.wrong
    else if (failure.fieldCodes.containsKey('currentPassword'))
      SettingsField.current: SettingsGap.invalid,
  };

  static Map<String, String> _passwordServerGaps(ValidationFailure failure) => {
    if (_isIncorrectPassword(failure))
      SettingsField.current: SettingsGap.wrong
    else if (failure.fieldCodes.containsKey('currentPassword'))
      SettingsField.current: SettingsGap.invalid,
    if (failure.fieldCodes.containsKey('password'))
      SettingsField.next: SettingsGap.invalid,
  };

  static bool _isIncorrectPassword(ValidationFailure failure) =>
      (failure.code ?? failure.serverMessage) == 'incorrect_password' ||
      failure.firstCodeFor(SettingsField.current) == SettingsGap.wrong ||
      failure.fieldCodes['currentPassword']?.contains('incorrect_password') ==
          true;

  /// A field was typed in: its error goes.
  void edited(String field) {
    if (!state.gaps.containsKey(field)) return;
    emit(state.copyWith(gaps: {...state.gaps}..remove(field)));
  }
}
