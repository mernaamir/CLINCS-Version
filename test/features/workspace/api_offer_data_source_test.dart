import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/offers/data/repositories/offer_repository_impl.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/offer.dart';
import 'package:urclinic_clinic_app/features/offers/domain/services/offer_check.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_offer_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

import '../../helpers/fake_http.dart';

const _bootstrap = {
  'account': {
    'name': {'ar': 'Clinic', 'en': 'Clinic'},
    'updatedAt': 'account-v1',
  },
  'branches': [
    {
      'id': 1,
      'state': 'active',
      'published': true,
      'hasUnpublishedChanges': false,
      'updatedAt': 'v1',
      'profile': {
        'name': {'ar': 'First branch', 'en': 'First branch'},
      },
    },
    {
      'id': 2,
      'state': 'active',
      'published': true,
      'hasUnpublishedChanges': false,
      'updatedAt': 'v2',
      'profile': {
        'name': {'ar': 'Second branch', 'en': 'Second branch'},
      },
    },
  ],
  'appointments': <Object?>[],
  'offers': [
    {
      'id': 3,
      'branchId': 1,
      'specialityId': 9,
      'text': null,
      'discount': 20,
      'serviceIds': [12],
      'booked': 3,
      'paused': '2027-01-19 10:00:00',
      'from': '2027-01-17',
      'to': '2027-02-01',
    },
    {
      'id': 4,
      'branchId': 2,
      'specialityId': null,
      'text': 'Follow-up discount',
      'discount': 10,
      'serviceIds': <int>[],
      'booked': 0,
      'paused': null,
      'from': '2027-01-17',
      'to': '2027-02-01',
    },
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Offer customOffer() => Offer(
    id: '',
    percent: 15,
    from: DateTime(2027, 1, 21),
    to: DateTime(2027, 1, 31),
    text: 'Follow-up offer',
  );

  test(
    'reads and writes branch offers with the latest branch revision',
    () async {
      var version = 1;
      final writes = <List<Object?>>[];
      final adapter = FakeHttpAdapter((request) {
        if (request.path == '/bootstrap') return jsonResponse(200, _bootstrap);
        writes.add([request.method, request.path, request.data]);
        final path = request.path;
        return jsonResponse(200, {
          'id': path.endsWith('/3') ? 3 : 7,
          'updatedAt': 'v${++version}',
        });
      });
      final (api, session) = await signedInApi(adapter);
      final workspace = WorkspaceRemoteDataSource(api, session);
      final source = ApiOfferDataSource(
        workspace,
        BranchWriter(api, workspace),
      );

      final otherBranch = (await source.offers('2')).single;
      expect(otherBranch.text, 'Follow-up discount');
      final first = (await source.offers('1')).single;
      expect(first.paused, isTrue);
      expect(first.booked, 3);
      expect(first.specialityId, '9');
      expect(first.serviceIds, ['12']);

      final created = await source.save('1', customOffer());
      expect(created.id, '7');
      final edited = await source.save('1', first);
      expect(edited.booked, 3);
      expect(edited.paused, isTrue);
      expect((await source.setPaused('1', '3', paused: false)).paused, isFalse);
      expect((await source.setPaused('1', '3', paused: true)).paused, isTrue);
      await source.delete('1', '7');

      expect(writes, [
        [
          'POST',
          '/branches/1/offers',
          {
            'discount': 15,
            'serviceIds': <int>[],
            'specialityId': null,
            'text': 'Follow-up offer',
            'from': '2027-01-21',
            'to': '2027-01-31',
            'updatedAt': 'v1',
          },
        ],
        [
          'PUT',
          '/branches/1/offers/3',
          {
            'discount': 20,
            'serviceIds': [12],
            'specialityId': 9,
            'from': '2027-01-17',
            'to': '2027-02-01',
            'updatedAt': 'v2',
          },
        ],
        [
          'PUT',
          '/branches/1/offers/3',
          {'paused': false, 'updatedAt': 'v3'},
        ],
        [
          'PUT',
          '/branches/1/offers/3',
          {'paused': true, 'updatedAt': 'v4'},
        ],
        [
          'DELETE',
          '/branches/1/offers/7',
          {'updatedAt': 'v5'},
        ],
      ]);
      expect((await source.offers('1')).single.booked, 3);
      expect((await source.offers('2')).single, otherBranch);
      expect((await workspace.branch('1')).hasChanges, isTrue);
    },
  );

  test(
    'presents field errors and reloads the snapshot after a stale write',
    () async {
      var attempts = 0;
      final adapter = FakeHttpAdapter((request) {
        if (request.path == '/bootstrap') return jsonResponse(200, _bootstrap);
        if (++attempts == 1) {
          return jsonResponse(422, {
            'errors': {
              'serviceIds.0': ['exists'],
            },
          });
        }
        return jsonResponse(409, {'message': 'stale'});
      });
      final (api, session) = await signedInApi(adapter);
      final workspace = WorkspaceRemoteDataSource(api, session);
      final repository = OfferRepositoryImpl(
        ApiOfferDataSource(workspace, BranchWriter(api, workspace)),
      );

      final rejected = await repository.save('1', customOffer());
      final failure = (rejected as Err<Offer>).failure as ValidationFailure;
      expect(failure.fieldCodes, {
        OfferField.services: ['exists'],
      });
      expect(
        (await repository.save('1', customOffer()) as Err<Offer>).failure,
        isA<ConflictFailure>(),
      );
      await repository.offers('1');
      expect(adapter.paths, [
        '/bootstrap',
        '/branches/1/offers',
        '/branches/1/offers',
        '/bootstrap',
      ]);
    },
  );
}
