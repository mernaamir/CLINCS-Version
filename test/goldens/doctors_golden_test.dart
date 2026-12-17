import 'package:alchemist/alchemist.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/shell/shell_doctors_page.dart';
import 'package:urclinic_clinic_app/core/design_system/widgets/month_calendar.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/text/app_format.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctor_form/pages/doctor_form_args.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/doctors/cubit/doctors_cubit.dart';
import 'package:urclinic_clinic_app/features/doctors/presentation/times/cubit/times_cubit.dart';

import '../helpers/golden.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

typedef _Act = Future<void> Function(WidgetTester tester);

/// «التخصصات والأطباء», its sheets and the doctor form on the mock
/// clinic at 2:20 pm (phase 8).
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  /// [child] with Hawalli chosen and the catalogue loaded (unless [load]
  /// is false: the skeleton). Sheets open under the same providers.
  Widget withDoctors(Widget child, {bool load = true}) {
    final branches = sl<BranchCubit>();
    final doctors = sl<DoctorsCubit>();
    final times = sl<TimesCubit>();
    branches.load().then((_) {
      branches.select('hawalli');
      if (load) {
        doctors.load('hawalli');
        times.load('hawalli');
      }
    });
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: branches),
        BlocProvider.value(value: doctors),
        BlocProvider.value(value: times),
      ],
      child: ScaffoldMessenger(
        child: Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => Scaffold(body: child)),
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

  String digits(WidgetTester tester, int n) =>
      AppFormat.of(tester.element(find.byType(Scaffold).first)).number(n);

  Widget timesPage({bool load = true}) =>
      withDoctors(const ShellTimesPage(), load: load);

  /// «إضافة إجازة» with Monday 7 December chosen: three bookings fall
  /// on it.
  Future<void> leaveOnMonday(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('times_leave_new'.tr()),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tap(tester, find.text('times_leave_new'.tr()));
    await tap(tester, find.text('times_leave_from'.tr()));
    final seventh = digits(tester, 7);
    await tap(
      tester,
      find.descendant(
        of: find.byType(MonthCalendar),
        matching: find.text(seventh),
      ),
    );
  }

  Widget list({bool load = true}) =>
      withDoctors(const ShellDoctorsPage(), load: load);

  /// The form for Dr Fahad, or a new doctor in Surgery.
  Widget form({bool edit = true}) => withDoctors(
    FutureBuilder(
      future: sl<CatalogueRepository>().catalogue('hawalli'),
      builder: (context, snapshot) {
        if (snapshot.data == null) return const SizedBox();
        final catalogue = (snapshot.data! as Ok<Catalogue>).value;
        return ShellDoctorFormPage(
          args: edit
              ? DoctorFormArgs.edit(
                  branchId: 'hawalli',
                  catalogue: catalogue,
                  doctor: catalogue.doctor('d-fahad')!,
                )
              : DoctorFormArgs.create(
                  branchId: 'hawalli',
                  catalogue: catalogue,
                  specialityId: 's-surgery',
                ),
        );
      },
    ),
  );

  final states = <(String, Widget Function(), _Act?)>[
    ('list', list, null),
    ('loading', () => list(load: false), null),
    (
      'add_speciality',
      list,
      (tester) => tap(tester, find.text('doctors_add_speciality'.tr())),
    ),
    (
      'add_service',
      list,
      (tester) => tap(tester, find.text('doctors_add_service'.tr()).first),
    ),
    (
      'pick_speciality',
      list,
      (tester) => tap(tester, find.text('doctors_add_doctor'.tr())),
    ),
    (
      'link',
      list,
      (tester) => tap(tester, find.text('doctors_add_here'.tr()).first),
    ),
    (
      'delete_doctor',
      list,
      (tester) => tap(tester, find.text('doctors_delete'.tr()).first),
    ),
    ('form_edit', form, null),
    (
      'form_new_blocked',
      () => form(edit: false),
      (tester) => tap(tester, find.text('doctor_form_save'.tr())),
    ),
    (
      'time_sheet',
      form,
      (tester) async {
        // The form builds lazily: scroll to the times.
        final add = find.text('week_times_add'.tr());
        while (add.evaluate().isEmpty) {
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -300),
          );
          await tester.pumpAndSettle();
        }
        await tap(tester, add.first);
      },
    ),
    ('times', timesPage, null),
    ('times_loading', () => timesPage(load: false), null),
    (
      'times_on_leave',
      timesPage,
      (tester) async {
        // Dr Fahad off from today to Thursday.
        final times = sl<TimesCubit>();
        await tester.runAsync(
          () => times.addLeave(times.today, DateTime(2026, 12, 10)),
        );
        await tester.pumpAndSettle();
      },
    ),
    ('times_leave_bookings', timesPage, leaveOnMonday),
    (
      'times_leave_reason',
      timesPage,
      (tester) async {
        await leaveOnMonday(tester);
        await tap(tester, find.text('times_leave_cancel'.tr()));
        await tap(
          tester,
          find.text(
            'times_leave_confirm'.tr(namedArgs: {'count': digits(tester, 2)}),
          ),
        );
      },
    ),
  ];

  for (final (name, page, act) in states) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'doctors: $name (${locale.languageCode})',
        fileName: 'doctors_${name}_${locale.languageCode}',
        pumpBeforeTest: (tester) async {
          await settleGolden(tester);
          await act?.call(tester);
        },
        builder: () => goldenRoot(locale: locale, page: true, child: page()),
      );
    }
  }
}
