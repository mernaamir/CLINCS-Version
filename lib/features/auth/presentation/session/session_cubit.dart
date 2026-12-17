import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/auth/domain/entities/clinic_account.dart';
import 'package:urclinic_clinic_app/features/auth/domain/repositories/auth_repository.dart';

/// The app-wide session: who is signed in, and whether the last session
/// ended on its own (plan §8). The router redirects from it.
final class SessionState extends Equatable {
  const SessionState({
    this.account,
    this.expired = false,
    this.lastEmail,
    this.hasSavedSession = false,
    this.isSigningOut = false,
  });

  /// The approved clinic account, or null when signed out.
  final ClinicAccount? account;

  /// The session ended on this device; sign-in explains why (canvas
  /// SessionExpired).
  final bool expired;

  /// Kept for the sign-in form after the session ends.
  final String? lastEmail;

  final bool hasSavedSession;
  final bool isSigningOut;

  bool get isSignedIn => account != null || hasSavedSession;

  @override
  List<Object?> get props => [
    account,
    expired,
    lastEmail,
    hasSavedSession,
    isSigningOut,
  ];
}

/// One instance for the app (registered as a singleton): the router and
/// every page read the same session.
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(
    this._repository, {
    bool hasSavedSession = false,
    Stream<void>? sessionExpired,
  }) : super(SessionState(hasSavedSession: hasSavedSession)) {
    _expirySubscription = sessionExpired?.listen((_) => expire());
  }

  final AuthRepository _repository;
  StreamSubscription<void>? _expirySubscription;

  void signedIn(ClinicAccount account) {
    assert(account.isApproved, 'Pending accounts stay on PendingApproval');
    emit(SessionState(account: account));
  }

  /// Fills the account when the app restored a credential from storage.
  Future<void> loadAccount() async {
    final initial = state;
    if (!initial.hasSavedSession ||
        initial.account != null ||
        initial.isSigningOut) {
      return;
    }
    final result = await _repository.currentAccount();
    if (isClosed || !identical(state, initial)) return;
    if (result case Ok(:final value)) updateAccount(value);
  }

  void updateAccount(ClinicAccount account) {
    if (!isClosed &&
        state.isSignedIn &&
        !state.isSigningOut &&
        account.isApproved) {
      emit(SessionState(account: account));
    }
  }

  /// The server ended the session (401 outside sign-in).
  void expire() {
    if (state.isSigningOut) return;
    final email = state.account?.email ?? state.lastEmail;
    emit(SessionState(expired: true, lastEmail: email));
  }

  Future<void> signOut() async {
    if (state.isSigningOut) return;
    emit(
      SessionState(
        account: state.account,
        expired: state.expired,
        lastEmail: state.lastEmail,
        hasSavedSession: state.hasSavedSession,
        isSigningOut: true,
      ),
    );
    try {
      await _repository.signOut();
    } finally {
      if (!isClosed) emit(const SessionState());
    }
  }

  @override
  Future<void> close() async {
    await _expirySubscription?.cancel();
    await super.close();
  }
}
