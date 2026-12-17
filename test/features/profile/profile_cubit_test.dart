import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/core/error/failure.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/core/result/result.dart';
import 'package:urclinic_clinic_app/core/state/load_status.dart';
import 'package:urclinic_clinic_app/features/appointments/data/datasources/fake_appointment_data_source.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/catalogue_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/data/repositories/profile_repository_impl.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/repositories/profile_repository.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/services/profile_check.dart';
import 'package:urclinic_clinic_app/features/profile/presentation/cubit/profile_cubit.dart';

import '../../helpers/disk_asset_bundle.dart';
import '../../helpers/shell_fakes.dart';

/// «ملف العيادة» on the mock clinic. Hawalli is complete; Mangaf has no
/// English address, a map link the server can't place and no speciality.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAppointmentDataSource store;
  late ProfileCubit cubit;

  setUp(() {
    store = FakeAppointmentDataSource(
      clock: FixedClock(),
      bundle: DiskAssetBundle(),
      latency: Duration.zero,
    );
    cubit = ProfileCubit(
      ProfileRepositoryImpl(store),
      CatalogueRepositoryImpl(store),
    );
  });

  test('a gallery upload preserves unsaved fields and gallery edits', () async {
    await cubit.load('hawalli');
    final oldGallery = cubit.state.saved.gallery;
    cubit.removeImage(0);
    cubit.setText(ProfileField.phone, '29998888');

    expect(
      await cubit.uploadPhoto(ProfilePhotoKind.gallery, (
        name: 'new.png',
        bytes: Uint8List(1),
        mimeType: 'image/png',
      )),
      const Ok(true),
    );

    expect(cubit.state.form.phone, '29998888');
    expect(cubit.state.form.gallery, [
      ...oldGallery.skip(1),
      cubit.state.saved.gallery.last,
    ]);
    expect(cubit.state.saved.gallery, hasLength(oldGallery.length + 1));
    expect(cubit.state.dirty, isTrue);
    expect(cubit.state.mediaBusy, isFalse);
  });
  tearDown(() => cubit.close());

  test('loads the saved profile into the form', () async {
    await cubit.load('hawalli');
    final state = cubit.state;
    expect(state.status, LoadStatus.ready);
    expect(state.form, state.saved);
    expect(state.form.hours[2], const [Period(540, 780), Period(960, 1260)]);
    expect(state.hasSpeciality, isTrue);
    expect(state.gaps, isEmpty);
    expect(state.missing, isEmpty);
  });

  test('nothing is marked until a save is refused', () async {
    await cubit.load('mangaf');
    expect(cubit.state.gaps, isEmpty);
    final failure = await cubit.save();
    expect(failure, isA<ValidationFailure>());
    expect(cubit.state.showErrors, isTrue);
    expect(cubit.state.gapFor(ProfileField.addressEn), ProfileGap.required);
    expect(cubit.state.drafts, 0);
  });

  test('whitespace is empty', () async {
    await cubit.load('hawalli');
    cubit.setText(ProfileField.nameEn, '   ');
    await cubit.save();
    expect(cubit.state.gapFor(ProfileField.nameEn), ProfileGap.required);
  });

  test('another governorate clears an area outside it', () async {
    await cubit.load('hawalli');
    cubit.setGovernorate('hawalli');
    expect(cubit.state.form.areaId, 'hawalli');
    cubit.setGovernorate('ahmadi');
    expect(cubit.state.form.areaId, isNull);
    cubit.setArea('mangaf');
    expect(cubit.state.form.areaId, 'mangaf');
  });

  test('the phone has eight digits and the link is Google Maps', () async {
    await cubit.load('hawalli');
    cubit
      ..setText(ProfileField.phone, '2261')
      ..setText(ProfileField.mapsUrl, 'https://example.com/place');
    await cubit.save();
    expect(cubit.state.gapFor(ProfileField.phone), ProfileGap.length);
    expect(cubit.state.gapFor(ProfileField.mapsUrl), ProfileGap.notGoogle);
  });

  test('a period that ends first, or two that overlap, can\'t save', () async {
    await cubit.load('hawalli');
    cubit.replacePeriod(4, 0, const Period(960, 900));
    expect(periodProblem(cubit.state.form.hours[4]), PeriodProblem.order);
    cubit
      ..replacePeriod(4, 0, const Period(540, 1260))
      ..addPeriod(4, const Period(1200, 1320));
    expect(periodProblem(cubit.state.form.hours[4]), PeriodProblem.overlap);
    expect(await cubit.save(), isA<ValidationFailure>());
    cubit.removePeriod(4, 1);
    expect(periodProblem(cubit.state.form.hours[4]), isNull);
  });

  test('a link the server can\'t place comes back on the field', () async {
    await cubit.load('mangaf');
    cubit.setText(ProfileField.addressEn, 'Block 4, Street 20');
    final failure = await cubit.save();
    expect(failure, isA<ValidationFailure>());
    expect(cubit.state.gapFor(ProfileField.mapsUrl), ProfileGap.unresolved);
    cubit.setText(
      ProfileField.mapsUrl,
      'https://maps.app.goo.gl/Mangaf4Street20',
    );
    expect(cubit.state.gapFor(ProfileField.mapsUrl), isNull);
    expect(await cubit.save(), isNull);
    expect(cubit.state.form.mapsResolved, isTrue);
  });

  test('a save is a draft and the trimmed values come back', () async {
    await cubit.load('hawalli');
    final generation = cubit.state.generation;
    cubit
      ..setText(ProfileField.phone, ' 22614481 ')
      ..toggleInsurer('kic')
      ..moveImage(0, 1)
      ..removeBranchImage();
    expect(await cubit.save(), isNull);
    final state = cubit.state;
    expect(state.saved.phone, '22614481');
    expect(state.saved.insurerIds, contains('kic'));
    expect(state.saved.gallery.first, const MediaImage('g-hawalli-2'));
    expect(state.saved.branchImage, isNull);
    expect(state.form, state.saved);
    expect(state.drafts, 1);
    expect(state.revision, 1);
    expect(state.generation, greaterThan(generation));
  });

  test('a refused publish lists what is missing, live', () async {
    await cubit.load('mangaf');
    cubit.showMissing(await store.gaps('mangaf'));
    expect(cubit.state.missing, [
      ProfileField.addressEn,
      ProfileField.mapsUrl,
      ProfileField.specialities,
    ]);
    expect(cubit.state.gapFor(ProfileField.mapsUrl), ProfileGap.unresolved);
    cubit.setText(ProfileField.addressEn, 'Block 4');
    expect(cubit.state.missing, isNot(contains(ProfileField.addressEn)));
  });

  test('leaving drops what was not saved', () async {
    await cubit.load('hawalli');
    cubit.setText(ProfileField.nameAr, '');
    await cubit.save();
    cubit.discard();
    expect(cubit.state.form, cubit.state.saved);
    expect(cubit.state.showErrors, isFalse);
  });

  test('a branch without a profile starts empty', () async {
    await cubit.load('ahmadi');
    expect(cubit.state.status, LoadStatus.ready);
    expect(cubit.state.form.name.ar, isEmpty);
    expect(cubit.state.form.hours.every((d) => d.isEmpty), isTrue);
  });

  test('a refusal that names no field of the form is a message', () async {
    final refusing = ProfileCubit(
      _RefusingRepository(ProfileRepositoryImpl(store)),
      CatalogueRepositoryImpl(store),
    );
    addTearDown(refusing.close);
    await refusing.load('hawalli');
    final failure = await refusing.save();
    expect(
      failure,
      isA<ServerFailure>().having((f) => f.statusCode, 'status', 422),
    );
    expect(refusing.state.showErrors, isFalse);
    expect(refusing.state.saving, isFalse);
    expect(refusing.state.drafts, 0);
  });
}

/// The server refuses every save on a field the form does not have.
final class _RefusingRepository implements ProfileRepository {
  _RefusingRepository(this._inner);

  final ProfileRepository _inner;

  @override
  Future<Result<ProfileData>> profile(
    String branchId, {
    bool refresh = false,
  }) => _inner.profile(branchId, refresh: refresh);

  @override
  Future<Result<ProfileData>> blank() => _inner.blank();

  @override
  Future<Result<ProfileData?>> uploadPhoto(
    String branchId,
    ProfilePhotoKind kind,
    ImageUpload image,
  ) => _inner.uploadPhoto(branchId, kind, image);

  @override
  Future<Result<BranchProfile>> save(
    String branchId,
    BranchProfile profile, {
    bool requireHours = true,
    bool saveDetails = true,
    BranchProfile? originalMedia,
  }) async => const Err(
    ValidationFailure(
      code: 'profile_invalid',
      fieldCodes: {
        'departments': ['required'],
      },
    ),
  );
}
