import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/profile_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/branches/domain/entities/branch.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/api_profile_data_source.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/branch_writer.dart';
import 'package:urclinic_clinic_app/features/workspace/data/datasources/workspace_remote_data_source.dart';

import '../../helpers/fake_http.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeHttpAdapter adapter;
  late WorkspaceRemoteDataSource workspace;
  late ApiProfileDataSource source;
  late ProfileRepositoryImpl profiles;
  final writes = <List<Object?>>[];
  var version = 1;

  setUp(() async {
    writes.clear();
    version = 1;
    adapter = FakeHttpAdapter((request) {
      if (request.path == '/bootstrap') return jsonResponse(200, _workspace);
      writes.add([request.method, request.path, request.data]);
      return jsonResponse(200, {'updatedAt': 'v${++version}'});
    });
    final (api, session) = await signedInApi(adapter);
    workspace = WorkspaceRemoteDataSource(api, session);
    source = ApiProfileDataSource(workspace, BranchWriter(api, workspace));
    profiles = ProfileRepositoryImpl(source);
  });

  test('the profile comes from the snapshot, with the lists', () async {
    final data = await source.profile('1');
    expect(data.profile.name, const LocalizedName(ar: 'حولي', en: 'Hawalli'));
    expect(data.profile.governorateId, '3');
    expect(data.profile.mapsResolved, isTrue);
    expect(data.profile.hours.first, const [Period(540, 780)]);
    expect(data.profile.insurerIds, {'7'});
    expect(data.profile.gallery, const [
      MediaImage('11', url: 'https://cdn.test/11.png'),
      MediaImage('12', url: 'https://cdn.test/12.png'),
      MediaImage('13', url: 'https://cdn.test/13.png'),
    ]);
    // The branch has no logo of its own: the account's is shown.
    expect(data.logo, const MediaImage('https://cdn.test/account.png'));
    expect(data.governorates.single.areas.single.id, '30');
    expect(data.insurers.map((i) => i.id), ['7', '8']);
  });

  test('a branch not in the snapshot is not found', () async {
    await expectLater(
      source.profile('9'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 404)),
    );
  });

  test('a new form starts empty with the lists and the account logo', () async {
    final data = await source.blank();
    expect(data.profile, const BranchProfile());
    expect(data.logo, const MediaImage('https://cdn.test/account.png'));
    expect(data.insurers, hasLength(2));
  });

  test(
    'uploads the logo with the branch revision and reloads its URL',
    () async {
      const url = 'https://cdn.test/branch-logo.png';
      var uploaded = false;
      adapter.respond = (request) {
        if (request.path == '/bootstrap') {
          return jsonResponse(
            200,
            uploaded ? _workspaceWithLogo(url) : _workspace,
          );
        }
        expect(request.method, 'POST');
        expect(request.path, '/branches/1/media/logo');
        final form = request.data as FormData;
        expect(form.fields.map((field) => (field.key, field.value)), [
          ('updatedAt', 'v1'),
        ]);
        final image = form.files.single;
        expect(image.key, 'image');
        expect(image.value.filename, 'logo.png');
        expect(image.value.contentType.toString(), 'image/png');
        uploaded = true;
        return jsonResponse(200, {'updatedAt': 'v2', 'photoId': null});
      };

      final result = await profiles.uploadPhoto(
        '1',
        ProfilePhotoKind.logo,
        _logoImage(),
      );

      expect(
        (result as Ok<ProfileData?>).value?.branchLogo,
        const MediaImage(url),
      );
      expect((await source.profile('1')).logo, const MediaImage(url));
      expect((await workspace.branch('1')).version, 'v2');
      expect(adapter.paths, [
        '/bootstrap',
        '/branches/1/media/logo',
        '/bootstrap',
      ]);
    },
  );

  for (final (label, refreshStatus) in [
    ('no logo in bootstrap', 200),
    ('bootstrap error', 503),
  ]) {
    test('an accepted upload stays successful with $label', () async {
      var uploaded = false;
      adapter.respond = (request) {
        if (request.path == '/bootstrap') {
          return uploaded && refreshStatus != 200
              ? jsonResponse(refreshStatus, {})
              : jsonResponse(200, _workspace);
        }
        uploaded = true;
        return jsonResponse(200, {'updatedAt': 'v2', 'photoId': null});
      };

      final result = await profiles.uploadPhoto(
        '1',
        ProfilePhotoKind.logo,
        _logoImage(),
      );
      expect((result as Ok<ProfileData?>).value?.branchLogo, isNull);
      expect(adapter.paths, [
        '/bootstrap',
        '/branches/1/media/logo',
        '/bootstrap',
      ]);
      if (refreshStatus == 200) {
        expect((await workspace.branch('1')).version, 'v2');
        expect((await source.profile('1')).branchLogo, isNull);
      }
    });
  }

  for (final kind in [ProfilePhotoKind.branch, ProfilePhotoKind.gallery]) {
    test('uploads ${kind.name} and reads the preview from bootstrap', () async {
      const url = 'https://cdn.test/new-photo.png';
      var uploaded = false;
      adapter.respond = (request) {
        if (request.path == '/bootstrap') {
          return jsonResponse(
            200,
            !uploaded
                ? _workspace
                : {
                    ..._workspace,
                    'branches': [
                      {
                        ..._branches.single,
                        'updatedAt': 'v2',
                        if (kind == ProfilePhotoKind.branch) 'photo': url,
                        if (kind == ProfilePhotoKind.gallery)
                          'insidePhotos': [
                            ..._branches.single['insidePhotos']!
                                as List<Object?>,
                            {'id': 14, 'url': url},
                          ],
                      },
                    ],
                  },
          );
        }
        expect(request.method, 'POST');
        expect(request.path, '/branches/1/media/${kind.name}');
        final form = request.data as FormData;
        expect(form.fields.single.value, 'v1');
        expect(form.fields.single.key, 'updatedAt');
        expect(form.files.single.key, 'image');
        uploaded = true;
        return jsonResponse(200, {'updatedAt': 'v2'});
      };

      final result = await profiles.uploadPhoto('1', kind, _logoImage());
      final profile = (result as Ok<ProfileData?>).value!.profile;
      final photo = kind == ProfilePhotoKind.branch
          ? profile.branchImage
          : profile.gallery.last;
      expect(
        photo,
        MediaImage(kind == ProfilePhotoKind.branch ? url : '14', url: url),
      );
      expect(adapter.paths, [
        '/bootstrap',
        '/branches/1/media/${kind.name}',
        '/bootstrap',
      ]);
    });
  }

  for (final (label, response) in [
    (
      'top-level message',
      {'message': 'The image field has invalid image dimensions.'},
    ),
    (
      'image field error',
      {
        'message': 'Validation failed',
        'errors': {
          'image': ['dimensions'],
        },
      },
    ),
  ]) {
    test('recognizes 422 invalid dimensions from the $label', () async {
      adapter.respond = (request) => request.path == '/bootstrap'
          ? jsonResponse(200, _workspace)
          : jsonResponse(422, response);

      await expectLater(
        source.uploadPhoto('1', ProfilePhotoKind.logo, _logoImage()),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'status', 422)
              .having((error) => error.code, 'code', ProfileGap.logoDimensions),
        ),
      );
      expect((await workspace.branch('1')).version, 'v1');
      expect((await source.profile('1')).branchLogo, isNull);
      expect(adapter.paths, ['/bootstrap', '/branches/1/media/logo']);
    });
  }

  test('only the profile is sent when nothing else changed', () async {
    final before = (await source.profile('1')).profile;
    final saved = await source.save(
      '1',
      before.copyWith(
        name: const LocalizedName(ar: ' حولي ٢ ', en: 'Hawalli 2'),
        mapsUrl: 'https://maps.app.goo.gl/new',
        mapsResolved: false,
      ),
    );

    expect(writes, [
      [
        'PUT',
        '/branches/1/profile',
        {
          'profile': {
            'name': {'ar': 'حولي ٢', 'en': 'Hawalli 2'},
            'address': {'ar': 'شارع', 'en': 'Street'},
            'governorateId': 3,
            'areaId': 30,
            'phone': '22223333',
            'mapsUrl': 'https://maps.app.goo.gl/new',
            'hours': [
              [
                {'from': '09:00', 'to': '13:00'},
              ],
              <Object?>[],
              <Object?>[],
              <Object?>[],
              <Object?>[],
              <Object?>[],
              <Object?>[],
            ],
            // Sent back unchanged.
            'departments': [
              {
                'id': 5,
                'name': {'ar': 'أسنان', 'en': 'Dental'},
                'services': [
                  {
                    'id': 50,
                    'name': {'ar': 'تنظيف', 'en': 'Cleaning'},
                  },
                ],
              },
            ],
          },
          'updatedAt': 'v1',
        },
      ],
    ]);
    expect(saved.name.ar, 'حولي ٢');
    expect(saved.mapsResolved, isTrue);

    // Every view sees the saved profile and the branch's new name.
    expect((await source.profile('1')).profile, saved);
    final branch = await workspace.branch('1');
    expect(branch.name, saved.name);
    expect(branch.hasChanges, isTrue);
    expect(branch.version, 'v2');
    expect(writes, hasLength(1));
  });

  test('insurers, the branch picture and the gallery follow the '
      'profile, each with the last revision', () async {
    final before = (await source.profile('1')).profile;
    await source.save(
      '1',
      before.copyWith(
        insurerIds: {'7', '8'},
        clearBranchImage: true,
        // 12 removed, 13 moved to the top.
        gallery: const [MediaImage('13'), MediaImage('11')],
      ),
    );

    expect(
      [for (final w in writes) '${w[0]} ${w[1]}'],
      [
        'PUT /branches/1/profile',
        'PUT /branches/1/insurance',
        'DELETE /branches/1/media/branch',
        'DELETE /branches/1/media/gallery',
        'POST /branches/1/media/gallery',
      ],
    );
    expect(writes[1][2], {
      'ids': [7, 8],
      'updatedAt': 'v2',
    });
    expect(writes[2][2], {'updatedAt': 'v3'});
    expect(writes[3][2], {'photoId': 12, 'updatedAt': 'v4'});
    expect(writes[4][2], {'photoId': 13, 'by': -1, 'updatedAt': 'v5'});
  });

  test('a picture moved down is reached by moving the others up', () async {
    final before = (await source.profile('1')).profile;
    await source.save(
      '1',
      before.copyWith(
        gallery: const [MediaImage('12'), MediaImage('13'), MediaImage('11')],
      ),
    );
    expect(
      [
        for (final w in writes.skip(1))
          (w[2]! as Map<String, Object?>)['photoId'],
      ],
      [12, 13],
    );
  });

  test('a stale profile is refused and the snapshot read again', () async {
    adapter.respond = (request) {
      if (request.path == '/bootstrap') return jsonResponse(200, _workspace);
      return jsonResponse(409, {'message': 'stale'});
    };
    final before = (await source.profile('1')).profile;
    await expectLater(
      source.save('1', before),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
    );
    await source.profile('1');
    expect(adapter.paths.where((p) => p == '/bootstrap'), hasLength(2));
  });
}

ImageUpload _logoImage() => (
  name: 'logo.png',
  bytes: Uint8List.fromList([1, 2, 3]),
  mimeType: 'image/png',
);

Map<String, Object?> _workspaceWithLogo(String url) => {
  ..._workspace,
  'branches': [
    {..._branches.single, 'logo': url, 'updatedAt': 'v2'},
  ],
};

const _workspace = {
  'account': {
    'name': {'ar': 'عيادة', 'en': 'Clinic'},
    'logo': 'https://cdn.test/account.png',
    'updatedAt': 'account-v1',
  },
  'branches': _branches,
  'appointments': <Object?>[],
  'governorates': [
    {
      'id': 3,
      'name': {'ar': 'حولي', 'en': 'Hawalli'},
      'areas': [
        {
          'id': 30,
          'name': {'ar': 'السالمية', 'en': 'Salmiya'},
        },
      ],
    },
  ],
  'insurance': [
    {
      'id': 7,
      'name': {'ar': 'أ', 'en': 'A'},
    },
    {
      'id': 8,
      'name': {'ar': 'ب', 'en': 'B'},
    },
  ],
};

const _branches = [
  {
    'id': 1,
    'state': 'active',
    'published': true,
    'hasUnpublishedChanges': false,
    'updatedAt': 'v1',
    'profile': {
      'name': {'ar': 'حولي', 'en': 'Hawalli'},
      'address': {'ar': 'شارع', 'en': 'Street'},
      'governorateId': 3,
      'areaId': 30,
      'phone': '22223333',
      'mapsUrl': 'https://maps.app.goo.gl/abc',
      'hours': [
        [
          {'from': '09:00', 'to': '13:00'},
        ],
        <Object?>[],
        <Object?>[],
        <Object?>[],
        <Object?>[],
        <Object?>[],
        <Object?>[],
      ],
      'departments': [
        {
          'id': 5,
          'name': {'ar': 'أسنان', 'en': 'Dental'},
          'services': [
            {
              'id': 50,
              'name': {'ar': 'تنظيف', 'en': 'Cleaning'},
            },
          ],
        },
      ],
    },
    'insuranceIds': [7],
    'photo': 'https://cdn.test/branch.png',
    'logo': null,
    'insidePhotos': [
      {'id': 11, 'url': 'https://cdn.test/11.png'},
      {'id': 12, 'url': 'https://cdn.test/12.png'},
      {'id': 13, 'url': 'https://cdn.test/13.png'},
    ],
  },
];
