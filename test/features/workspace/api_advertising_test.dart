import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/features/offers/data/repositories/offer_repository_impl.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';
import 'package:urclinic_clinic_app/features/offers/domain/services/ad_check.dart';
import 'package:urclinic_clinic_app/features/offers/presentation/ads/cubit/ads_cubit.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_offer_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/shell_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'banner sends the file and keeps its receipt until it appears in history',
    () async {
      var booked = false;
      final adapter = FakeHttpAdapter((request) {
        if (request.path == '/bootstrap') {
          return jsonResponse(
            200,
            _snapshot([
              {
                'id': 8,
                'branchId': 2,
                'type': 'banner',
                'start': '2026-12-11',
                'duration': 1,
              },
              if (booked)
                {
                  'id': 9,
                  'branchId': 1,
                  'type': 'banner',
                  'start': '2026-12-07',
                  'duration': 2,
                  'status': 'booked',
                  'bookedFrom': '2026-12-08',
                  'bookedTo': '2026-12-21',
                },
            ]),
          );
        }
        expect(request.method, 'POST');
        expect(request.path, '/branches/1/ad-requests');
        final form = request.data as FormData;
        expect(Map.fromEntries(form.fields), {
          'type': 'banner',
          'start': '2026-12-07',
          'duration': '2',
          'contactEmail': 'ads@example.test',
          'contactPhone': '',
          'updatedAt': 'branch-v1',
        });
        expect(form.files.single.key, 'image');
        expect(form.files.single.value.filename, 'banner.png');
        return jsonResponse(200, {'id': 9});
      });
      final (api, session) = await signedInApi(adapter);
      final workspace = WorkspaceRemoteDataSource(api, session);
      final source = ApiOfferDataSource(
        workspace,
        BranchWriter(api, workspace),
      );
      final initial = await source.adRequests('1');
      expect(initial.requests, isEmpty);
      expect(initial.incomplete, isFalse);

      final request = await source.requestAd('1', (
        type: AdType.banner,
        start: DateTime(2026, 12, 7),
        weeks: 2,
        email: 'ads@example.test',
        phone: '',
        image: (name: 'banner.png', bytes: Uint8List(1), mimeType: 'image/png'),
      ));
      expect(request.id, '9');
      expect(request.status, AdStatus.pending);
      expect((await source.adRequests('1')).requests, [request]);

      booked = true;
      final updated = (await source.adRequests('1')).requests.single;
      expect(updated.status, AdStatus.booked);
      expect(updated.bookedFrom, DateTime(2026, 12, 8));
      expect(updated.bookedTo, DateTime(2026, 12, 21));
      expect(
        (await source.adRequests('2')).requests.single.status,
        AdStatus.unknown,
      );
    },
  );

  test(
    'most searched uses multipart without a file and marks phone validation',
    () async {
      final adapter = FakeHttpAdapter((request) {
        if (request.path == '/bootstrap') {
          return jsonResponse(
            200,
            _snapshot([
              {'id': 8, 'branchId': 1},
            ]),
          );
        }
        final form = request.data as FormData;
        expect(Map.fromEntries(form.fields), {
          'type': 'most_searched',
          'start': '2026-12-07',
          'duration': '1',
          'contactEmail': '',
          'contactPhone': '50001234',
          'updatedAt': 'branch-v1',
        });
        expect(form.files, isEmpty);
        return jsonResponse(422, {
          'errors': {
            'contactPhone': ['invalid'],
          },
        });
      });
      final (api, session) = await signedInApi(adapter);
      final workspace = WorkspaceRemoteDataSource(api, session);
      final repository = OfferRepositoryImpl(
        ApiOfferDataSource(workspace, BranchWriter(api, workspace)),
      );
      final cubit = AdsCubit(repository, FixedClock());
      addTearDown(cubit.close);
      await cubit.load('1');
      expect(cubit.state.historyIncomplete, isTrue);
      cubit
        ..setType(AdType.mostSearched)
        ..setStart(cubit.tomorrow)
        ..setWeeks(1);
      expect(await cubit.send(), isA<ValidationFailure>());
      expect(adapter.paths, ['/bootstrap']);
      expect(cubit.state.gaps, {AdField.email: AdGap.contactRequired});
      cubit.setPhone('50001234');
      expect(await cubit.send(), isA<ValidationFailure>());
      expect(cubit.state.gaps, {AdField.phone: AdGap.invalid});
      expect(cubit.state.phone, '50001234');
      expect(cubit.state.sending, isFalse);
    },
  );

  test('maps the banner dimension response to the image field', () async {
    final adapter = FakeHttpAdapter(
      (request) => request.path == '/bootstrap'
          ? jsonResponse(200, _snapshot([]))
          : jsonResponse(422, {
              'message': 'The image field has invalid image dimensions.',
            }),
    );
    final (api, session) = await signedInApi(adapter);
    final workspace = WorkspaceRemoteDataSource(api, session);
    final repository = OfferRepositoryImpl(
      ApiOfferDataSource(workspace, BranchWriter(api, workspace)),
    );
    final cubit = AdsCubit(repository, FixedClock());
    addTearDown(cubit.close);
    await cubit.load('1');
    cubit
      ..setType(AdType.banner)
      ..setStart(cubit.tomorrow)
      ..setWeeks(1)
      ..setEmail('ads@example.test')
      ..setImage((
        name: 'banner.png',
        bytes: Uint8List(1),
        mimeType: 'image/png',
      ));

    expect(await cubit.send(), isA<ValidationFailure>());
    expect(cubit.state.gaps, {AdField.image: AdGap.imageDimensions});
    expect(cubit.state.image?.name, 'banner.png');
    expect(cubit.state.sent, isFalse);
    expect(adapter.paths, ['/bootstrap', '/branches/1/ad-requests']);
  });
}

Map<String, Object?> _snapshot(List<Object?> requests) => {
  'account': {
    'name': {'ar': 'Clinic', 'en': 'Clinic'},
    'updatedAt': 'account-v1',
  },
  'branches': [
    for (final id in [1, 2])
      {
        'id': id,
        'state': 'active',
        'published': true,
        'hasUnpublishedChanges': false,
        'updatedAt': 'branch-v$id',
        'profile': {
          'name': {'ar': 'Clinic', 'en': 'Clinic'},
        },
      },
  ],
  'appointments': <Object?>[],
  'adRequests': requests,
};
