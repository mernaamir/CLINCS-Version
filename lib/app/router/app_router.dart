import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/router/auth_routes.dart';
import 'package:urclinic_clinic_app/app/router/route_policies.dart';
import 'package:urclinic_clinic_app/app/router/stream_listenable.dart';
import 'package:urclinic_clinic_app/app/shell/shell_all_appointments_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_doctors_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_emergency_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/app/shell/shell_more_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_new_branch_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_notifications_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_offers_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_patients_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_profile_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_schedule_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_settings_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_today_page.dart';
import 'package:urclinic_clinic_app/app/shell/tab_shell.dart';
import 'package:urclinic_clinic_app/app/shell/tab_switcher.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/auth/presentation/session/session_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/pages/doctor_form_args.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/pages/offer_form_args.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/pages/phone_booking_page.dart';
import 'package:urclinic_clinic_app/features/today/presentation/pages/attendance_page.dart';

/// The app's routes. The four tabs are branches of one
/// `StatefulShellRoute`, so each tab keeps its place and scroll when the
/// user moves between them (decision 13).
///
/// While signed out only the auth screens open ([authRedirect]).
GoRouter buildAppRouter({
  required SessionCubit session,
  Listenable? refresh,
}) => GoRouter(
  initialLocation: AppRoutes.today,
  refreshListenable: refresh ?? StreamListenable(session.stream),
  redirect: (context, state) => authRedirect(session.state, state.uri),
  routes: [
    ...buildAuthRoutes(),
    StatefulShellRoute(
      builder: (context, state, shell) => TabShell(navigationShell: shell),
      navigatorContainerBuilder: (context, shell, children) =>
          TabSwitcher(currentIndex: shell.currentIndex, children: children),
      branches: [
        _tab(
          AppRoutes.today,
          (_) => const ShellTodayPage(),
          pages: [_attendance, _allAppointments],
        ),
        _tab(
          AppRoutes.schedule,
          (_) => const ShellSchedulePage(),
          pages: [
            GoRoute(
              path: AppRoutes.phoneBooking,
              builder: (context, state) => PhoneBookingPage(
                args: state.extra! as PhoneBookingArgs,
                now: sl<Clock>().now,
              ),
            ),
          ],
        ),
        _tab(AppRoutes.emergency, (_) => const ShellEmergencyPage()),
        _tab(
          AppRoutes.more,
          (_) => const ShellMorePage(),
          pages: [
            _attendance,
            GoRoute(
              path: AppRoutes.patients,
              builder: (context, state) => const ShellPatientsPage(),
            ),
            _allAppointments,
            _doctors(AppRoutes.more),
            _times(),
            GoRoute(
              path: AppRoutes.offers,
              builder: (context, state) => const ShellOffersPage(),
              routes: [
                GoRoute(
                  path: AppRoutes.offerForm,
                  builder: (context, state) =>
                      ShellOfferFormPage(args: state.extra! as OfferFormArgs),
                ),
                GoRoute(
                  path: AppRoutes.adRequest,
                  builder: (context, state) => const ShellAdRequestPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

/// Opened from the counter on Today and from «المزيد».
final _attendance = GoRoute(
  path: AppRoutes.attendance,
  builder: (context, state) => AttendancePage(now: sl<Clock>().now),
);

final _allAppointments = GoRoute(
  path: AppRoutes.allAppointments,
  builder: (context, state) => const ShellAllAppointmentsPage(),
);

GoRoute _doctors(String parent, {bool returnAfterAdding = false}) => GoRoute(
  path: AppRoutes.doctors,
  builder: (context, state) => ShellDoctorsPage(
    formPath: '$parent/${AppRoutes.doctors}/${AppRoutes.doctorForm}',
    returnAfterAdding: returnAfterAdding,
  ),
  routes: [
    GoRoute(
      path: AppRoutes.doctorForm,
      builder: (context, state) =>
          ShellDoctorFormPage(args: state.extra! as DoctorFormArgs),
    ),
  ],
);

GoRoute _times() => GoRoute(
  path: AppRoutes.times,
  builder: (context, state) => const ShellTimesPage(),
);

/// One main tab: its page under the shared header, and the pages it opens.
/// Those stay inside the tab, so the tab bar stays too (KB R72).
StatefulShellBranch _tab(
  String root,
  WidgetBuilder body, {
  List<RouteBase> pages = const [],
}) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: root,
      builder: (context, state) => ShellPage(
        tabRoot: root,
        body: Builder(builder: body),
      ),
      routes: [
        ...pages,
        GoRoute(
          path: AppRoutes.notifications,
          builder: (context, state) => const ShellNotificationsPage(),
        ),
        GoRoute(
          path: AppRoutes.clinicProfile,
          builder: (context, state) => ShellProfilePage(root: root),
        ),
        GoRoute(
          path: AppRoutes.settings,
          builder: (context, state) => ShellSettingsPage(root: root),
        ),
        GoRoute(
          path: AppRoutes.newBranch,
          builder: (context, state) => ShellNewBranchPage(
            root: root,
            creating: state.uri.queryParameters[AppRoutes.createQuery] == '1',
          ),
          routes: [
            _doctors('$root/${AppRoutes.newBranch}', returnAfterAdding: true),
            _times(),
          ],
        ),
      ],
    ),
  ],
);
