import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/catalogue_repository_impl.dart';
import 'package:urclinic_clinic_app/features/offers/data/datasources/fake_offer_data_source.dart';
import 'package:urclinic_clinic_app/features/offers/data/repositories/offer_repository_impl.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/domain/services/ad_check.dart';
import 'package:urclinic_clinic_app/features/offers/domain/services/offer_check.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/cubit/ads_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offer_form/cubit/offer_form_cubit.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/offers/cubit/offers_cubit.dart';

import '../../helpers/disk_asset_bundle.dart';
import '../../helpers/shell_fakes.dart';

/// «العروض» and «اطلب إعلان» on the mock clinic, Sunday 6 December 2026.
/// Hawalli: whitening (active), check-up and cleaning (January), a paused
/// offer with its own text and wisdom teeth (ended in September).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late OfferRepositoryImpl offers;
  late CatalogueRepositoryImpl catalogue;
  final today = DateTime(2026, 12, 6);

  setUp(() {
    offers = OfferRepositoryImpl(
      FakeOfferDataSource(
        clock: FixedClock(),
        bundle: DiskAssetBundle(),
        latency: Duration.zero,
      ),
    );
    catalogue = CatalogueRepositoryImpl(
      FakeAppointmentDataSource(
        clock: FixedClock(),
        bundle: DiskAssetBundle(),
        latency: Duration.zero,
      ),
    );
  });

  Future<List<Offer>> all() async =>
      (await offers.offers('hawalli') as Ok<List<Offer>>).value;

  group('offer status', () {
    Offer offer(DateTime from, DateTime to, {bool paused = false}) => Offer(
      id: 'o',
      percent: 10,
      from: from,
      to: to,
      text: 'x',
      paused: paused,
    );

    test('active, later, paused and ended (R31)', () {
      expect(
        offer(today, DateTime(2026, 12, 7)).statusOn(today),
        OfferStatus.active,
      );
      expect(
        offer(DateTime(2026, 12, 7), DateTime(2026, 12, 9)).statusOn(today),
        OfferStatus.later,
      );
      expect(
        offer(today, DateTime(2026, 12, 9), paused: true).statusOn(today),
        OfferStatus.paused,
      );
      // The last day still counts.
      expect(
        offer(DateTime(2026, 12, 1), today).statusOn(today),
        OfferStatus.active,
      );
      expect(
        offer(
          DateTime(2026, 12, 1),
          DateTime(2026, 12, 5),
          paused: true,
        ).statusOn(today),
        OfferStatus.expired,
      );
    });
  });

  group('offerGaps', () {
    Map<String, String> gaps({
      int? percent = 20,
      bool other = false,
      String? speciality = 's',
      List<String> services = const ['v'],
      String text = '',
      DateTime? from,
      DateTime? to,
    }) => offerGaps(
      percent: percent,
      other: other,
      specialityId: speciality,
      serviceIds: services,
      text: text,
      from: from ?? today,
      to: to ?? DateTime(2026, 12, 7),
    );

    test('a complete offer has none', () => expect(gaps(), isEmpty));

    test('the discount is 1 to 100', () {
      expect(gaps(percent: 0)[OfferField.percent], OfferGap.range);
      expect(gaps(percent: 101)[OfferField.percent], OfferGap.range);
      expect(gaps(percent: null)[OfferField.percent], OfferGap.required);
      expect(gaps(percent: 100), isEmpty);
    });

    test('a service is needed, or the text for «أخرى»', () {
      expect(gaps(services: [])[OfferField.services], OfferGap.required);
      expect(gaps(speciality: null)[OfferField.speciality], OfferGap.required);
      expect(gaps(other: true, text: '  ')[OfferField.text], OfferGap.required);
      expect(gaps(other: true, text: 'خ' * 60), isEmpty);
      expect(
        gaps(other: true, text: 'خ' * 61)[OfferField.text],
        OfferGap.length,
      );
    });

    test('the end is strictly after the start', () {
      expect(gaps(to: today)[OfferField.to], OfferGap.order);
      expect(gaps(to: DateTime(2026, 12, 5))[OfferField.to], OfferGap.order);
    });
  });

  group('OffersCubit', () {
    late OffersCubit cubit;
    setUp(() async {
      cubit = OffersCubit(offers, catalogue, FixedClock());
      await cubit.load('hawalli');
    });
    tearDown(() => cubit.close());

    test('lists the offers with the catalogue', () {
      expect(cubit.state.status, LoadStatus.ready);
      expect(cubit.state.offers, hasLength(4));
      expect(cubit.state.catalogue.speciality('s-cosmetic'), isNotNull);
      expect(
        [for (final o in cubit.state.offers) o.statusOn(cubit.today)],
        [
          OfferStatus.active,
          OfferStatus.later,
          OfferStatus.paused,
          OfferStatus.expired,
        ],
      );
    });

    test('pausing, resuming and deleting are drafts', () async {
      final whitening = cubit.state.offers.first;
      expect(await cubit.setPaused(whitening, paused: true), isNull);
      expect(cubit.state.offers.first.paused, isTrue);
      expect(await cubit.setPaused(whitening, paused: false), isNull);
      expect(await cubit.delete(whitening), isNull);
      expect(cubit.state.offers, hasLength(3));
      expect(cubit.state.drafts, 3);
    });

    test('a branch without offers is empty', () async {
      await cubit.load('jahra');
      expect(cubit.state.status, LoadStatus.ready);
      expect(cubit.state.offers, isEmpty);
    });
  });

  group('OfferFormCubit', () {
    test('a new offer needs its fields, then saves', () async {
      final form = OfferFormCubit(offers, branchId: 'hawalli');
      expect(await form.save(), isNull);
      expect(form.state.showErrors, isTrue);
      expect(form.state.gapFor(OfferField.percent), OfferGap.required);
      form
        ..setPercent('٢٥')
        ..setSpeciality('s-cosmetic')
        ..toggleService('v-veneers')
        ..setFrom(DateTime(2026, 12, 10))
        ..setTo(DateTime(2026, 12, 20));
      expect(form.state.percent, '25');
      final saved = await form.save();
      expect(saved, isNotNull);
      expect(saved!.id, isNotEmpty);
      expect(saved.serviceIds, ['v-veneers']);
      expect(await all(), hasLength(5));
      await form.close();
    });

    test('another speciality clears the services; «أخرى» takes text', () {
      final form = OfferFormCubit(offers, branchId: 'hawalli')
        ..setSpeciality('s-cosmetic')
        ..toggleService('v-whitening')
        ..setSpeciality('s-general');
      expect(form.state.serviceIds, isEmpty);
      form
        ..toggleService('v-checkup')
        ..setOther();
      expect(form.state.other, isTrue);
      expect(form.state.specialityId, isNull);
      expect(form.state.serviceIds, isEmpty);
    });

    test('the end before the start shows at once', () {
      final form = OfferFormCubit(offers, branchId: 'hawalli')
        ..setFrom(DateTime(2026, 12, 10))
        ..setTo(DateTime(2026, 12, 10));
      expect(form.state.showErrors, isFalse);
      expect(form.state.gapFor(OfferField.to), OfferGap.order);
      expect(form.state.gapFor(OfferField.percent), isNull);
    });

    test('editing keeps the offer and its bookings', () async {
      final ortho = (await all())[2];
      final form = OfferFormCubit(offers, branchId: 'hawalli', offer: ortho)
        ..setText('خصم على أول جلستين تقويم');
      final saved = await form.save();
      expect(saved!.id, ortho.id);
      expect(saved.paused, isTrue);
      expect(saved.booked, 1);
      expect(saved.text, 'خصم على أول جلستين تقويم');
    });
  });

  group('AdsCubit', () {
    late AdsCubit cubit;
    setUp(() async {
      cubit = AdsCubit(offers, FixedClock());
      await cubit.load('hawalli');
    });
    tearDown(() => cubit.close());

    test('lists the requests', () {
      expect(
        [for (final r in cubit.state.requests) r.status],
        [AdStatus.pending, AdStatus.booked, AdStatus.declined],
      );
      expect(cubit.state.requests.last.message, isNotEmpty);
    });

    test('a request needs a type, a start and weeks', () async {
      expect(await cubit.send(), isA<ValidationFailure>());
      expect(cubit.state.gaps[AdField.type], AdGap.required);
    });

    test('a request starts tomorrow or later and goes in as new', () async {
      expect(cubit.tomorrow, DateTime(2026, 12, 7));
      cubit
        ..setType(AdType.banner)
        ..setStart(cubit.tomorrow)
        ..setWeeks(2)
        ..setEmail('clinic@example.test')
        ..setImage((
          name: 'banner.png',
          bytes: Uint8List(1),
          mimeType: 'image/png',
        ));
      expect(cubit.state.end, DateTime(2026, 12, 20));
      expect(await cubit.send(), isNull);
      expect(cubit.state.sent, isTrue);
      expect(cubit.state.requests.first.status, AdStatus.pending);
      expect(cubit.state.requests.first.days, 14);
      cubit.again();
      expect(cubit.state.sent, isFalse);
      expect(cubit.state.type, isNull);
      expect(cubit.state.requests, hasLength(4));
    });

    test('the server refuses today', () async {
      final result = await offers.requestAd('hawalli', (
        type: AdType.mostSearched,
        start: today,
        weeks: 1,
        email: 'clinic@example.test',
        phone: '',
        image: null,
      ));
      expect(result, isA<Err<AdRequest>>());
    });
  });
}
