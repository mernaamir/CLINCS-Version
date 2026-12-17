import 'package:alchemist/alchemist.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/app/shell/shell_today_page.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/pages/attendance_page.dart';

import '../helpers/golden.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

typedef _Act = Future<void> Function(WidgetTester tester);

/// Today's drawn states on the mock clinic at 2:20 pm (phase 4).
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  /// Fresh cubits on the mock data, with [branch] chosen and its day
  /// loaded (unless [load] is false: the skeleton).
  Widget withDay(Widget child, {String branch = 'hawalli', bool load = true}) {
    final branches = sl<BranchCubit>();
    final notifications = sl<NotificationsCubit>();
    final today = sl<TodayCubit>();
    branches.load().then((_) {
      branches.select(branch);
      if (load) today.load(branch);
    });
    notifications.load();
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: branches),
        BlocProvider.value(value: notifications),
        BlocProvider.value(value: today),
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

  Widget today({String branch = 'hawalli', bool load = true}) => withDay(
    branch: branch,
    load: load,
    const Scaffold(
      body: ShellPage(tabRoot: AppRoutes.today, body: ShellTodayPage()),
    ),
  );

  Widget attendance() =>
      withDay(Scaffold(body: AttendancePage(now: sl<Clock>().now)));

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final states = <(String, Widget Function(), _Act?)>[
    ('full', today, null),
    ('loading', () => today(load: false), null),
    ('frozen', () => today(branch: 'jahra'), null),
    ('unpublished', () => today(branch: 'salmiya'), null),
    ('deleted', () => today(branch: 'farwaniya'), null),
    (
      'marked',
      today,
      (tester) => tap(
        tester,
        find.widgetWithText(AppButton, 'appt_mark_attended'.tr()).first,
      ),
    ),
    (
      'appointment_sheet',
      today,
      (tester) => tap(tester, find.text('نورة العجمي')),
    ),
    ('phone_sheet', today, (tester) => tap(tester, find.text('جاسم البلوشي'))),
    (
      'cancel_sheet_error',
      today,
      (tester) async {
        await tap(tester, find.text('دانة المطيري'));
        await tap(tester, find.text('appt_cancel'.tr()));
        await tap(tester, find.text('appt_cancel'.tr()).last);
      },
    ),
    ('attendance_pending', attendance, null),
    (
      'attendance_all',
      attendance,
      (tester) => tap(tester, find.text('attendance_tab_all'.tr())),
    ),
  ];

  for (final (name, page, act) in states) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'today: $name (${locale.languageCode})',
        fileName: 'today_${name}_${locale.languageCode}',
        pumpBeforeTest: (tester) async {
          await settleGolden(tester);
          await act?.call(tester);
        },
        builder: () => goldenRoot(locale: locale, page: true, child: page()),
      );
    }
  }
}
