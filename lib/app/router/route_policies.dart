import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';

/// Where the router sends the user, or null to stay.
///
/// - Signed out: only the auth screens. Anything else goes to sign-in,
///   which remembers the page so the user returns to it (SH-08).
/// - Signed in: the auth screens are behind them; go to the remembered
///   page or Today (CM-ACC-01).
String? authRedirect(SessionState session, Uri uri) {
  final onAuth = AppRoutes.auth.contains(uri.path);
  if (!session.isSignedIn) {
    if (onAuth) return null;
    final from = uri.toString();
    return Uri(
      path: AppRoutes.signIn,
      queryParameters: from == AppRoutes.today ? null : {'from': from},
    ).toString();
  }
  if (!onAuth) return null;
  final from = uri.queryParameters['from'];
  return from != null && from.startsWith('/') && !from.startsWith('//')
      ? from
      : AppRoutes.today;
}
