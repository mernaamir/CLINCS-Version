import 'package:alchemist/alchemist.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_emergency_page.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_button.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_switch.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:urclinic_clinic_app/features/today/presentation/cubit/today_cubit.dart';

import '../helpers/golden.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

typedef _Act = Future<void> Function(WidgetTester tester);

/// Emergency's drawn states on the mock clinic at 2:20 pm (phase 6).
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  /// Fresh cubits on the mock data, with [branch] chosen and today's
  /// requests loaded (unless [load] is false: the skeleton).
  Widget emergency({String branch = 'hawalli', bool load = true}) {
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
      child: ScaffoldMessenger(
        child: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => const Scaffold(
              body: ShellPage(
                tabRoot: AppRoutes.emergency,
                body: ShellEmergencyPage(),
              ),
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

  final states = <(String, Widget Function(), _Act?)>[
    ('requests', emergency, null),
    ('loading', () => emergency(load: false), null),
    (
      'marked',
      emergency,
      (tester) => tap(
        tester,
        find.widgetWithText(AppButton, 'today_emergency_arrived'.tr()).first,
      ),
    ),
    ('pending_off', emergency, (tester) => tap(tester, find.byType(AppSwitch))),
    ('off', () => emergency(branch: 'jahra'), null),
  ];

  for (final (name, page, act) in states) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'emergency: $name (${locale.languageCode})',
        fileName: 'emergency_${name}_${locale.languageCode}',
        pumpBeforeTest: (tester) async {
          await settleGolden(tester);
          await act?.call(tester);
        },
        builder: () => goldenRoot(locale: locale, page: true, child: page()),
      );
    }
  }
}
