import 'package:alchemist/alchemist.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/router/app_routes.dart';
import 'package:urclinic_clinic_app/app/shell/shell_profile_page.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';

import '../helpers/golden.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

typedef _Act = Future<void> Function(WidgetTester tester);

/// «ملف العيادة» on the mock clinic (phase 9): Hawalli as saved, Mangaf
/// after «نشر» was refused.
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  /// The page for [branchId] (the skeleton unless [load]); [missing]
  /// replays a refused publish.
  Widget page({
    String branchId = 'hawalli',
    bool load = true,
    bool missing = false,
  }) {
    final branches = sl<BranchCubit>();
    final profile = sl<ProfileCubit>();
    branches.load().then((_) async {
      branches.select(branchId);
      if (!load) return;
      await profile.load(branchId);
      if (missing) {
        profile.showMissing(
          await sl<FakeAppointmentDataSource>().gaps(branchId),
        );
      }
    });
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: branches),
        BlocProvider.value(value: profile),
      ],
      child: ScaffoldMessenger(
        child: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) =>
                const Scaffold(body: ShellProfilePage(root: AppRoutes.more)),
          ),
        ),
      ),
    );
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The page builds lazily: drag until [finder] exists, then show it.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    while (finder.evaluate().isEmpty) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
  }

  final states = <(String, Widget Function(), _Act?)>[
    ('profile', page, null),
    ('profile_loading', () => page(load: false), null),
    ('profile_missing', () => page(branchId: 'mangaf', missing: true), null),
    (
      'profile_save_blocked',
      page,
      (tester) async {
        await tester.enterText(find.byType(TextField).first, ' ');
        await tester.pumpAndSettle();
        await tap(tester, find.text('profile_save'.tr()));
      },
    ),
    (
      'profile_hours',
      page,
      (tester) async {
        // Thursday from 4:00 pm to 3:00 pm (canvas Profile).
        sl<ProfileCubit>().replacePeriod(4, 0, const Period(960, 900));
        await tester.pumpAndSettle();
        await scrollTo(tester, find.text('profile_period_order'.tr()));
      },
    ),
    (
      'profile_media',
      page,
      (tester) => scrollTo(tester, find.text('profile_gallery_add'.tr())),
    ),
    (
      'profile_period_sheet',
      page,
      (tester) async {
        await scrollTo(tester, find.text('profile_open_day'.tr()));
        await tap(tester, find.text('profile_open_day'.tr()));
      },
    ),
  ];
  for (final (name, child, act) in states) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'profile: $name (${locale.languageCode})',
        fileName: '${name}_${locale.languageCode}',
        pumpBeforeTest: (tester) async {
          await settleGolden(tester);
          await act?.call(tester);
        },
        builder: () => goldenRoot(locale: locale, page: true, child: child()),
      );
    }
  }
}
