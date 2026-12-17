import 'package:alchemist/alchemist.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_all_appointments_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/app/shell/shell_more_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_patients_page.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/all_appointments/presentation/cubit/all_appointments_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:urclinic_clinic_app/features/patients/presentation/cubit/patients_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

import '../helpers/golden.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

typedef _Act = Future<void> Function(WidgetTester tester);

/// «المزيد», «المرضى» and «كل المواعيد» drawn states on the mock clinic at
/// 2:20 pm (phase 7).
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  /// [body] under the shared header (a tab page) or alone (a sub-page),
  /// with every cubit loaded for [branch] unless [load] is false.
  Widget page(
    Widget body, {
    String branch = 'hawalli',
    bool load = true,
    bool tab = false,
  }) {
    final branches = sl<BranchCubit>();
    final notifications = sl<NotificationsCubit>();
    final today = sl<TodayCubit>();
    final patients = sl<PatientsCubit>();
    final all = sl<AllAppointmentsCubit>();
    branches.load().then((_) {
      branches.select(branch);
      if (load) {
        today.load(branch);
        patients.load(branch);
        all.load(branch);
      }
    });
    notifications.load();
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: branches),
        BlocProvider.value(value: notifications),
        BlocProvider.value(value: today),
        BlocProvider.value(value: patients),
        BlocProvider.value(value: all),
      ],
      child: ScaffoldMessenger(
        child: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              body: tab ? ShellPage(tabRoot: AppRoutes.more, body: body) : body,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pumpAndSettle();
  }

  final states = <(String, Widget Function(), _Act?)>[
    ('list', () => page(const ShellMorePage(), tab: true), null),
    ('patients', () => page(const ShellPatientsPage()), null),
    (
      'patients_search',
      () => page(const ShellPatientsPage()),
      (tester) => type(tester, 'نورة'),
    ),
    (
      'patients_no_match',
      () => page(const ShellPatientsPage()),
      (tester) => type(tester, 'زززز'),
    ),
    (
      'patients_empty',
      () => page(const ShellPatientsPage(), branch: 'salmiya'),
      null,
    ),
    (
      'patients_loading',
      () => page(const ShellPatientsPage(), load: false),
      null,
    ),
    ('all_day', () => page(const ShellAllAppointmentsPage()), null),
    (
      'all_range',
      () => page(const ShellAllAppointmentsPage()),
      (tester) => tap(tester, find.text('all_period_range'.tr())),
    ),
    (
      'all_range_invalid',
      () => page(const ShellAllAppointmentsPage()),
      (tester) async {
        await tap(tester, find.text('all_period_range'.tr()));
        await sl<AllAppointmentsCubit>().setTo(DateTime(2026, 12, 5));
        await tester.pumpAndSettle();
      },
    ),
    (
      'all_closed',
      () => page(const ShellAllAppointmentsPage()),
      (tester) => tap(tester, find.byType(TextButton)),
    ),
    (
      'all_empty',
      () => page(const ShellAllAppointmentsPage(), branch: 'salmiya'),
      null,
    ),
    (
      'all_loading',
      () => page(const ShellAllAppointmentsPage(), load: false),
      null,
    ),
  ];

  for (final (name, builder, act) in states) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'more: $name (${locale.languageCode})',
        fileName: 'more_${name}_${locale.languageCode}',
        pumpBeforeTest: (tester) async {
          await settleGolden(tester);
          await act?.call(tester);
        },
        builder: () => goldenRoot(locale: locale, page: true, child: builder()),
      );
    }
  }
}
