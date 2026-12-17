import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/router/route_policies.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';

import '../../helpers/auth_fakes.dart';

void main() {
  const out = SessionState();
  const signedIn = SessionState(account: approvedAccount);

  test('signed out: auth screens stay, everything else goes to sign-in', () {
    expect(authRedirect(out, Uri.parse('/register')), isNull);
    expect(authRedirect(out, Uri.parse('/today')), '/sign-in');
    expect(
      authRedirect(out, Uri.parse('/schedule')),
      '/sign-in?from=%2Fschedule',
    );
  });

  test('signed in: back to the page the session ended on (SH-08)', () {
    expect(authRedirect(signedIn, Uri.parse('/sign-in')), '/today');
    expect(
      authRedirect(signedIn, Uri.parse('/sign-in?from=%2Fschedule')),
      '/schedule',
    );
    expect(authRedirect(signedIn, Uri.parse('/schedule')), isNull);
  });

  test('"from" never leaves the app', () {
    expect(
      authRedirect(signedIn, Uri.parse('/sign-in?from=https://evil.example')),
      '/today',
    );
    expect(
      authRedirect(signedIn, Uri.parse('/sign-in?from=//evil.example')),
      '/today',
    );
  });
}
