import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/time/clock.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/branches/domain/services/publish_check.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_branch_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

import '../../helpers/fake_http.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHttpAdapter adapter;
  late ApiBranchDataSource source;
  final writes = <List<Object?>>[];
  var bootstraps = 0;

  /// Answers every write with [answer]; `/bootstrap` with the workspace.
  void answer(
    ResponseBody Function(RequestOptions) respond, {
    ResponseBody Function()? bootstrap,
  }) => adapter.respond = (request) {
    if (request.path == '/bootstrap') {
      bootstraps++;
      return bootstrap?.call() ?? jsonResponse(200, _workspace);
    }
    writes.add([request.method, request.path, request.data]);
    return respond(request);
  };

  setUp(() async {
    writes.clear();
    bootstraps = 0;
    adapter = FakeHttpAdapter((_) => throw StateError('No answer set'));
    answer((_) => jsonResponse(200, {'updatedAt': 'v2'}));
    final (api, session) = await signedInApi(adapter);
    final workspace = WorkspaceRemoteDataSource(api, session);
    source = ApiBranchDataSource(
      api,
      workspace,
      BranchWriter(api, workspace),
      const _Clock(),
    );
  });

  test('load maps the branches, their switch and the account', () async {
    final clinic = await source.load();
    expect(clinic.version, 'account-v1');
    final branch = clinic.branches.single;
    expect(branch.emergencyOn, isTrue);
    expect(branch.emergencyLive, isTrue);
    expect(branch.version, 'v1');
  });

  test('the emergency switch is saved as a change to publish', () async {
    final branch = await source.setEmergency('1', on: false);
    expect(writes, [
      [
        'PUT',
        '/branches/1/emergency',
        {'on': false, 'updatedAt': 'v1'},
      ],
    ]);
    expect(branch.emergencyOn, isFalse);
    expect(branch.emergencyPending, isTrue);
    expect(branch.hasChanges, isTrue);
    expect(branch.version, 'v2');
  });

  test('requests are sent and withdrawn by type', () async {
    final frozen = await source.requestFreeze('1');
    expect(frozen.freeze, FreezeRequest.pending);
    expect(frozen.freezeRequestedOn, DateTime(2027, 1, 15));
    expect((await source.cancelFreeze('1')).freeze, FreezeRequest.none);

    final deleting = await source.requestDelete('1');
    expect(deleting.request, BranchRequest.deletePending);
    expect(deleting.requestedOn, DateTime(2027, 1, 15));
    expect((await source.cancelDelete('1')).request, BranchRequest.none);

    await source.requestUnfreeze('1');
    await source.cancelUnfreeze('1');
    await source.requestRestore('1');
    await source.cancelRestore('1');
    expect(
      [for (final w in writes) '${w[0]} ${w[1]}'],
      [
        'POST /branches/1/requests/freeze',
        'DELETE /branches/1/requests/freeze',
        'POST /branches/1/requests/delete',
        'DELETE /branches/1/requests/delete',
        'POST /branches/1/requests/unfreeze',
        'DELETE /branches/1/requests/unfreeze',
        'POST /branches/1/requests/restore',
        'DELETE /branches/1/requests/restore',
      ],
    );
  });

  test(
    'submitting the first branch publishes it and reads its server state',
    () async {
      answer(
        (_) => jsonResponse(200, {'ok': true}),
        bootstrap: () => jsonResponse(
          200,
          _submissionWorkspace(
            published: writes.isNotEmpty,
            version: writes.isEmpty ? 'v1' : 'v2',
          ),
        ),
      );
      final branch = await source.sendForReview('1');
      expect(writes.single, [
        'POST',
        '/branches/1/publish',
        {'updatedAt': 'v1'},
      ]);
      expect(branch.lifecycle, BranchLifecycle.published);
      expect(branch.version, 'v2');
      expect(bootstraps, 2);
    },
  );

  for (final status in ['draft', 'rejected']) {
    test('a $status branch is sent for review and returns pending', () async {
      answer(
        (_) => jsonResponse(200, {'ok': true}),
        bootstrap: () => jsonResponse(
          200,
          _submissionWorkspace(
            id: 2,
            review: writes.isEmpty ? status : 'pending',
          ),
        ),
      );
      final branch = await source.publish('2');
      expect(writes.single, [
        'POST',
        '/branches/2/review',
        {'updatedAt': 'v1'},
      ]);
      expect(branch.lifecycle, BranchLifecycle.review);
      expect(branch.reviewStatus, BranchReviewStatus.pending);
    });
  }

  test('an approved branch uses publish', () async {
    answer(
      (_) => jsonResponse(200, {'ok': true}),
      bootstrap: () => jsonResponse(
        200,
        _submissionWorkspace(review: 'approved', published: writes.isNotEmpty),
      ),
    );
    expect(
      (await source.sendForReview('1')).lifecycle,
      BranchLifecycle.published,
    );
    expect(writes.single, [
      'POST',
      '/branches/1/publish',
      {'updatedAt': 'v1'},
    ]);
  });

  test('a pending branch does not send another request', () async {
    answer(
      (_) => throw StateError('Unexpected write'),
      bootstrap: () =>
          jsonResponse(200, _submissionWorkspace(review: 'pending')),
    );
    await expectLater(
      source.sendForReview('1'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          branchReviewPendingCode,
        ),
      ),
    );
    expect(writes, isEmpty);
  });

  test(
    'after stale, the next attempt uses the refreshed status and revision',
    () async {
      answer(
        (_) => writes.length == 1
            ? jsonResponse(409, {'message': 'stale'})
            : jsonResponse(200, {'ok': true}),
        bootstrap: () => jsonResponse(
          200,
          _submissionWorkspace(
            review: writes.isEmpty ? 'draft' : 'approved',
            version: writes.isEmpty ? 'v1' : 'v2',
            published: writes.length > 1,
          ),
        ),
      );
      await expectLater(
        source.sendForReview('1'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
      );
      expect(
        (await source.sendForReview('1')).lifecycle,
        BranchLifecycle.published,
      );
      expect(writes, [
        [
          'POST',
          '/branches/1/review',
          {'updatedAt': 'v1'},
        ],
        [
          'POST',
          '/branches/1/publish',
          {'updatedAt': 'v2'},
        ],
      ]);
    },
  );

  test(
    'a failed refresh after publish can retry without a second POST',
    () async {
      answer(
        (_) => jsonResponse(200, {'ok': true}),
        bootstrap: () => bootstraps == 2
            ? jsonResponse(503, {'message': 'unavailable'})
            : jsonResponse(
                200,
                _submissionWorkspace(published: writes.isNotEmpty),
              ),
      );
      await expectLater(
        source.publish('1'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 503)),
      );
      expect((await source.publish('1')).lifecycle, BranchLifecycle.published);
      expect(writes, hasLength(1));
      expect(bootstraps, 3);
    },
  );

  test('a refused publish names what is missing', () async {
    answer(
      (_) => jsonResponse(200, {
        'ok': false,
        'branch': true,
        'doctors': [4],
        'specialities': true,
        'logo': true,
      }),
    );
    await expectLater(
      source.publish('1'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'status', 422)
            .having((e) => e.code, 'code', branchIncompleteCode)
            .having((e) => e.fieldCodes, 'fields', {
              ProfileField.logo: [ProfileGap.required],
              ProfileField.specialities: [ProfileGap.required],
              ProfileField.doctors: [ProfileGap.required],
            }),
      ),
    );
  });

  test('renaming the clinic marks every open branch changed', () async {
    answer(
      (_) => jsonResponse(200, {
        'email': 'clinic@example.test',
        'status': 'approved',
        'name': {'ar': 'النور', 'en': 'Alnoor'},
        'updatedAt': 'account-v2',
      }),
    );
    final clinic = await source.renameClinic(
      const LocalizedName(ar: 'النور', en: 'Alnoor'),
    );
    expect(writes.single, [
      'PUT',
      '/account/name',
      {
        'updatedAt': 'account-v1',
        'name': {'ar': 'النور', 'en': 'Alnoor'},
      },
    ]);
    expect(clinic.clinicName, const LocalizedName(ar: 'النور', en: 'Alnoor'));
    expect(clinic.version, 'account-v2');
    expect(clinic.branches.single.hasChanges, isTrue);
  });

  test('a stale rename (409) makes the next load ask again', () async {
    answer((_) => jsonResponse(409, {'message': 'stale'}));
    await expectLater(
      source.renameClinic(const LocalizedName(ar: 'أ', en: 'A')),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
    );
    await source.load();
    expect(bootstraps, 2);
  });
}

class _Clock implements Clock {
  const _Clock();

  @override
  DateTime now() => DateTime(2027, 1, 15, 9, 30);
}

const _workspace = {
  'account': {
    'name': {'ar': 'عيادة', 'en': 'Clinic'},
    'updatedAt': 'account-v1',
  },
  'branches': [
    {
      'id': 1,
      'state': 'active',
      'published': true,
      'hasUnpublishedChanges': false,
      'emergencyOn': true,
      'updatedAt': 'v1',
      'profile': {
        'name': {'ar': 'حولي', 'en': 'Hawalli'},
      },
    },
  ],
  'appointments': <Object?>[],
};

Map<String, Object?> _submissionWorkspace({
  int id = 1,
  String? review,
  bool published = false,
  String version = 'v1',
}) => {
  ..._workspace,
  'branches': [
    {
      ...((_workspace['branches']! as List<Map<String, Object?>>).single),
      'id': id,
      'published': published,
      'updatedAt': version,
      if (review != null) 'review': {'status': review},
    },
  ],
};
