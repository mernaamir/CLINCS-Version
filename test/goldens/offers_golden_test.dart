import 'package:alchemist/alchemist.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/app/shell/shell_offers_page.dart';
import 'package:urclinic_clinic_app/core/di/service_locator.dart';
import 'package:urclinic_clinic_app/core/l10n/app_locales.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/catalogue.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/catalogue_repository.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_cubit.dart';
import 'package:urclinic_clinic_app/features/branches/presentation/cubit/branch_state.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/domain/repositories/offer_repository.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/pages/offer_form_args.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_cubit.dart';

import '../helpers/golden.dart';
import '../helpers/pump_app.dart';
import '../helpers/shell_fakes.dart';

typedef _Act = Future<void> Function(WidgetTester tester);

/// «العروض», «عرض جديد» and «اطلب إعلان» on the mock clinic at 2:20 pm
/// (phase 9).
void main() {
  setUpAll(initLocalizationForTests);
  setUp(registerShellFakes);
  tearDown(sl.reset);

  /// [child] with Hawalli chosen; the offers load unless [load] is false.
  Widget withOffers(Widget child, {bool load = true}) {
    final branches = sl<BranchCubit>();
    final offers = sl<OffersCubit>();
    branches.load().then((_) {
      branches.select('hawalli');
      if (load) offers.load('hawalli');
    });
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: branches),
        BlocProvider.value(value: offers),
      ],
      child: ScaffoldMessenger(
        child: Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => Scaffold(body: child)),
        ),
      ),
    );
  }

  /// «اطلب إعلان» reads the chosen branch when it opens, so it waits for it.
  Widget adPage() => withOffers(
    BlocBuilder<BranchCubit, BranchState>(
      buildWhen: (a, b) => a.selectedId != b.selectedId,
      builder: (context, state) => state.selectedId == null
          ? const SizedBox()
          : const ShellAdRequestPage(),
    ),
    load: false,
  );

  /// The requests load once the branch is chosen, after the first frame.
  Future<void> adsLoaded(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  /// The form, new or editing the paused offer with its own text.
  Widget form({bool edit = false}) => withOffers(
    FutureBuilder(
      future: Future.wait([
        sl<CatalogueRepository>().catalogue('hawalli'),
        sl<OfferRepository>().offers('hawalli'),
      ]),
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (data == null) return const SizedBox();
        final catalogue = (data[0] as Ok<Catalogue>).value;
        final offers = (data[1] as Ok<List<Offer>>).value;
        return ShellOfferFormPage(
          args: OfferFormArgs(
            branchId: 'hawalli',
            catalogue: catalogue,
            offer: edit ? offers[0] : null,
          ),
        );
      },
    ),
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The pages build lazily: drag until [finder] exists, then show it.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    for (var i = 0; finder.evaluate().isEmpty && i < 40; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
  }

  final states = <(String, Widget Function(), _Act?)>[
    ('offers', () => withOffers(const ShellOffersPage()), null),
    (
      'offers_loading',
      () => withOffers(const ShellOffersPage(), load: false),
      null,
    ),
    (
      'offers_ended',
      () => withOffers(const ShellOffersPage()),
      (tester) => scrollTo(tester, find.text('offers_status_expired'.tr())),
    ),
    ('offer_form_new', form, null),
    (
      'offer_form_errors',
      form,
      (tester) => tap(tester, find.text('offers_save'.tr())),
    ),
    (
      'offer_form_edit',
      () => form(edit: true),
      (tester) => scrollTo(tester, find.text('offers_preview'.tr())),
    ),
    (
      'offer_form_other',
      form,
      (tester) async {
        await tap(tester, find.text('offers_speciality'.tr()).last);
        await tap(tester, find.text('offers_other'.tr()).last);
      },
    ),
    ('ad_request', adPage, adsLoaded),
    (
      'ad_request_mine',
      adPage,
      (tester) async {
        await adsLoaded(tester);
        await scrollTo(
          tester,
          find.textContaining('ads_admin_message'.tr(), findRichText: true),
        );
      },
    ),
    (
      'ad_request_errors',
      adPage,
      (tester) async {
        await adsLoaded(tester);
        final send = find.text('ads_send'.tr());
        await scrollTo(tester, send);
        await tap(tester, send);
      },
    ),
  ];
  for (final (name, page, act) in states) {
    for (final locale in [AppLocales.arabic, AppLocales.english]) {
      goldenTest(
        'offers: $name (${locale.languageCode})',
        fileName: '${name}_${locale.languageCode}',
        pumpBeforeTest: (tester) async {
          await settleGolden(tester);
          await act?.call(tester);
        },
        builder: () => goldenRoot(locale: locale, page: true, child: page()),
      );
    }
  }
}
