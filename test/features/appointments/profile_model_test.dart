import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_clinic_app/features/appointments/data/models/profile_model.dart';
import 'package:urclinic_clinic_app/features/appointments/domain/entities/clinic_profile.dart';

void main() {
  test('an unfinished branch reads as an empty form', () {
    final profile = ProfileModel.fromApi(const {'id': 1});
    expect(profile, const BranchProfile());
  });

  test('hours are seven days from Sunday; a missing day is closed', () {
    final hours = ProfileModel.hours([
      [
        {'from': '08:30', 'to': '12:00'},
        {'from': '16:00', 'to': '21:15'},
      ],
    ]);
    expect(hours, hasLength(7));
    expect(hours.first, const [Period(510, 720), Period(960, 1275)]);
    expect(hours.skip(1).every((day) => day.isEmpty), isTrue);
  });

  test('the branch logo comes before the account logo', () {
    expect(ProfileModel.logo('b.png', 'a.png'), const MediaImage('b.png'));
    expect(ProfileModel.logo(null, 'a.png'), const MediaImage('a.png'));
    expect(ProfileModel.logo(null, null), isNull);
  });

  test('a saved link has its place', () {
    final profile = ProfileModel.fromApi(const {
      'profile': {'mapsUrl': 'https://maps.app.goo.gl/abc'},
    });
    expect(profile.mapsResolved, isTrue);
  });
}
