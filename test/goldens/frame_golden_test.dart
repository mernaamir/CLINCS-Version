import 'package:alchemist/alchemist.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_header.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/app_sheet.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/widgets/branch_picker_sheet.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/widgets/branch_status_bar.dart';
import 'package:urclinic_clinic_app/features/notifications/domain/repositories/notification_permission.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:urclinic_clinic_app/features/notifications/presentation/widgets/push_permission_sheet.dart';

import '../helpers/golden.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

typedef _Act = Future<void> Function(WidgetTester tester);

/// The frame's drawn states on the mock clinic (phase 3).
void main() {
  setUpAll(initLocalizationForTests);
  setUp(() => registerShellFakes(permission: PushPermission.notAsked));
  tearDown(sl.reset);

  /// Fresh cubits on the mock data, with [branch] chosen.
  Widget withClinic(Widget child, {String branch = 'hawalli'}) {
    final branches = sl<BranchCubit>();
    final notifications = sl<NotificationsCubit>();
    branches.load().then((_) => branches.select(branch));
    notifications.load();
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: branches),
        BlocProvider.value(value: notifications),
      ],
      child: child,
    );
  }

  Widget today({String branch = 'hawalli'}) => withClinic(
    branch: branch,
    Scaffold(
      body: ShellPage(
        tabRoot: AppRoutes.today,
        body: Column(
          children: [
            BranchStatusBar(
              onOpenClinicProfile: () {},
              onOpenNewBranch: () {},
              onOpenSettings: () {},
            ),
          ],
        ),
      ),
    ),
  );

  Widget notifications() => withClinic(
    Scaffold(
      body: Builder(
        builder: (context) => NotificationsPage(
          branchId: 'hawalli',
          branchLabel: 'header_branch_label'.tr(
            namedArgs: {
              'clinic': context.locale.languageCode == 'ar'
                  ? 'عيادة النور للأسنان'
                  : 'Alnoor Dental Clinic',
              'branch': context.locale.languageCode == 'ar'
                  ? 'حولي'
                  : 'Hawalli',
            },
          ),
          now: sl<Clock>().now,
          onOpenEmergency: () {},
        ),
      ),
    ),
  );

  final states = <(String, Widget Function(), _Act?)>[
    ('today_changes', today, null),
    ('today_frozen', () => today(branch: 'jahra'), null),
    ('today_deleted', () => today(branch: 'farwaniya'), null),
    (
      'branch_picker',
      () => withClinic(
        Material(
          child: Builder(
            builder: (context) => AppSheetBody(
              title: 'branch_picker_title'.tr(),
              subtitle: 'branch_picker_subtitle'.tr(),
              child: BranchPickerList(
                unreadFor: context.read<NotificationsCubit>().state.unreadFor,
              ),
            ),
          ),
        ),
      ),
      null,
    ),
    ('notifications_appointments', notifications, null),
    (
      'notifications_other',
      notifications,
      (tester) async {
        await tester.tap(find.text('notif_tab_other'.tr()));
        await tester.pumpAndSettle();
      },
    ),
    (
      'notifications_device_off',
      () {
        sl<NotificationsCubit>().decline();
        return notifications();
      },
      null,
    ),
    (
      'push_permission',
      () => Material(
        // Translated at build time, once the golden's language is loaded.
        child: Builder(
          builder: (_) => AppSheetBody(
            title: 'notif_permission_title'.tr(),
            lead: const PushPermissionBell(),
            child: const PushPermissionBody(),
          ),
        ),
      ),
      null,
    ),
  ];

  for (final (name, page, act) in states) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'frame: $name (${locale.languageCode})',
        fileName: 'frame_${name}_${locale.languageCode}',
        pumpBeforeTest: (tester) async {
          await settleGolden(tester);
          await act?.call(tester);
        },
        builder: () => goldenRoot(locale: locale, page: true, child: page()),
      );
    }
  }
}
