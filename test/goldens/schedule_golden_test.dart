import 'package:alchemist/alchemist.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/app/shell/shell_schedule_page.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/schedule.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/schedule_repository.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/cubit/schedule_cubit.dart';
import 'package:urclinic_clinic_app/features/schedule/presentation/pages/phone_booking_page.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

import '../helpers/golden.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

typedef _Act = Future<void> Function(WidgetTester tester);

/// Schedule's drawn states on the mock clinic at 2:20 pm (phase 5).
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  /// Fresh cubits on the mock data, with [branch] chosen and Schedule
  /// loaded (unless [load] is false: the skeleton).
  Widget withSchedule(
    Widget child, {
    String branch = 'hawalli',
    bool load = true,
  }) {
    final branches = sl<BranchCubit>();
    final notifications = sl<NotificationsCubit>();
    final schedule = sl<ScheduleCubit>();
    branches.load().then((_) {
      branches.select(branch);
      if (load) schedule.load(branch);
    });
    notifications.load();
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: branches),
        BlocProvider.value(value: notifications),
        BlocProvider.value(value: sl<TodayCubit>()),
        BlocProvider.value(value: schedule),
      ],
      // Sheets and toasts open inside the language and the cubits, as in
      // the app (the providers sit above its navigator).
      child: ScaffoldMessenger(
        child: Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => child),
        ),
      ),
    );
  }

  Widget schedule({String branch = 'hawalli', bool load = true}) =>
      withSchedule(
        branch: branch,
        load: load,
        const Scaffold(
          body: ShellPage(
            tabRoot: AppRoutes.schedule,
            body: ShellSchedulePage(),
          ),
        ),
      );

  Widget phone() => withSchedule(
    Scaffold(
      body: FutureBuilder(
        future: sl<ScheduleRepository>().doctors('hawalli'),
        builder: (context, snapshot) => snapshot.data == null
            ? const SizedBox()
            : PhoneBookingPage(
                now: sl<Clock>().now,
                args: PhoneBookingArgs(
                  branchId: 'hawalli',
                  doctor: (snapshot.data! as Ok<List<Doctor>>).value.first,
                  at: DateTime(2026, 12, 6, 18, 30),
                ),
              ),
      ),
    ),
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final states = <(String, Widget Function(), _Act?)>[
    ('day', schedule, null),
    ('loading', () => schedule(load: false), null),
    (
      'full_day',
      schedule,
      (tester) => tap(tester, find.text('sched_full'.tr()).first),
    ),
    ('unpublished', () => schedule(branch: 'salmiya'), null),
    ('frozen', () => schedule(branch: 'jahra'), null),
    (
      'doctor_picker',
      schedule,
      (tester) => tap(tester, find.text('sched_change'.tr())),
    ),
    (
      'date_picker',
      schedule,
      (tester) => tap(tester, find.text('sched_other_date'.tr())),
    ),
    ('phone_form', phone, null),
    (
      'phone_form_errors',
      phone,
      (tester) => tap(tester, find.text('phone_book'.tr())),
    ),
  ];

  for (final (name, page, act) in states) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'schedule: $name (${locale.languageCode})',
        fileName: 'schedule_${name}_${locale.languageCode}',
        pumpBeforeTest: (tester) async {
          await settleGolden(tester);
          await act?.call(tester);
        },
        builder: () => goldenRoot(locale: locale, page: true, child: page()),
      );
    }
  }
}
