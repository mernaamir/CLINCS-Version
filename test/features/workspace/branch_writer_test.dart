import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

import '../../helpers/fake_http.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHttpAdapter adapter;
  late WorkspaceRemoteDataSource workspace;
  late BranchWriter writer;
  final sent = <Object?>[];
  var bootstraps = 0;

  setUp(() async {
    sent.clear();
    bootstraps = 0;
    adapter = FakeHttpAdapter((request) {
      if (request.path == '/bootstrap') {
        bootstraps++;
        return jsonResponse(200, _workspace);
      }
      sent.add(request.data);
      return jsonResponse(200, {'updatedAt': 'v${sent.length + 1}'});
    });
    final (api, session) = await signedInApi(adapter);
    workspace = WorkspaceRemoteDataSource(api, session);
    writer = BranchWriter(api, workspace);
  });

  Future<String?> version() async => (await workspace.branch('1')).version;

  test('each change carries the last revision of its branch', () async {
    await writer.send(
      '1',
      '/branches/1/emergency',
      method: 'PUT',
      data: {'on': true},
    );
    expect(await version(), 'v2');
    await writer.send(
      '1',
      '/branches/1/emergency',
      method: 'PUT',
      data: {'on': false},
    );
    expect(sent, [
      {'on': true, 'updatedAt': 'v1'},
      {'on': false, 'updatedAt': 'v2'},
    ]);
    expect(await version(), 'v3');
    expect(bootstraps, 1);
  });

  test('an answer without a revision keeps the one held', () async {
    adapter.respond = (request) => request.path == '/bootstrap'
        ? jsonResponse(200, _workspace)
        : jsonResponse(200, {'ok': true});
    expect(await writer.send('1', '/branches/1/review', method: 'POST'), {
      'ok': true,
    });
    expect(await version(), 'v1');
  });

  test(
    'review keeps the acknowledged revision when bootstrap echoes the previous one',
    () async {
      await writer.send('1', '/branches/1/media/logo', method: 'POST');
      workspace.invalidate();
      await workspace.load();
      expect(await version(), 'v2');

      adapter.respond = (request) {
        if (request.path == '/bootstrap') return jsonResponse(200, _workspace);
        expect(request.data, {'updatedAt': 'v2'});
        return jsonResponse(200, {'ok': true});
      };
      expect(await writer.send('1', '/branches/1/review', method: 'POST'), {
        'ok': true,
      });
    },
  );

  test(
    'a review conflict reloads and retries with a different server revision',
    () async {
      await writer.send('1', '/branches/1/media/logo', method: 'POST');
      final oldBranches = _workspace['branches']! as List<Map<String, Object?>>;
      final newer = {
        ..._workspace,
        'branches': [
          {...oldBranches.single, 'updatedAt': 'v4'},
        ],
      };
      var conflicted = false;
      adapter.respond = (request) {
        if (request.path == '/bootstrap') return jsonResponse(200, newer);
        if (!conflicted) {
          expect(request.data, {'updatedAt': 'v2'});
          conflicted = true;
          return jsonResponse(409, {'message': 'stale'});
        }
        expect(request.data, {'updatedAt': 'v4'});
        return jsonResponse(200, {'ok': true});
      };
      await expectLater(
        writer.send('1', '/branches/1/review', method: 'POST'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'status',
            409,
          ),
        ),
      );
      expect(await writer.send('1', '/branches/1/review', method: 'POST'), {
        'ok': true,
      });
    },
  );

  test('a stale revision (409) makes the next load ask again', () async {
    adapter.respond = (request) {
      if (request.path == '/bootstrap') {
        bootstraps++;
        return jsonResponse(200, _workspace);
      }
      return jsonResponse(409, {'message': 'stale'});
    };
    await expectLater(
      writer.send('1', '/branches/1/emergency', method: 'PUT'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
    );
    await workspace.load();
    expect(bootstraps, 2);
  });

  test('an unknown branch is not sent', () async {
    await expectLater(
      writer.send('9', '/branches/9/emergency', method: 'PUT'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
    );
    expect(adapter.paths, ['/bootstrap']);
  });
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
      'updatedAt': 'v1',
      'profile': {
        'name': {'ar': 'حولي', 'en': 'Hawalli'},
      },
    },
  ],
  'appointments': <Object?>[],
};
