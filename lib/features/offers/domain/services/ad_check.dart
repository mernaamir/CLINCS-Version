import 'package:urclinic_clinic_app/core/media/image_upload.dart';
import 'package:urclinic_clinic_app/features/auth/domain/services/auth_validators.dart';
import 'package:urclinic_clinic_app/features/offers/domain/entities/ad_request.dart';

enum AdField { type, start, duration, email, phone, image }

enum AdGap {
  required,
  invalid,
  contactRequired,
  imageFormat,
  imageSize,
  imageDimensions,
}

Map<AdField, AdGap> adGaps({
  required AdType? type,
  required DateTime? start,
  required DateTime tomorrow,
  required int? weeks,
  required String email,
  required String phone,
  required ImageUpload? image,
}) => {
  if (type == null) AdField.type: AdGap.required,
  if (start == null)
    AdField.start: AdGap.required
  else if (start.isBefore(tomorrow))
    AdField.start: AdGap.invalid,
  if (weeks == null)
    AdField.duration: AdGap.required
  else if (weeks < 1 || weeks > AdRequest.maxWeeks)
    AdField.duration: AdGap.invalid,
  if (email.trim().isEmpty && phone.trim().isEmpty)
    AdField.email: AdGap.contactRequired
  else if (email.trim().isNotEmpty && !AuthValidators.isEmail(email))
    AdField.email: AdGap.invalid,
  if (type == AdType.banner)
    if (image == null)
      AdField.image: AdGap.required
    else
      AdField.image: ?adImageGap(image),
};

AdGap? adImageGap(ImageUpload image) {
  const formats = {'jpg', 'jpeg', 'png', 'webp'};
  final format = image.name.split('.').last.toLowerCase();
  if (image.bytes.isEmpty || !formats.contains(format)) {
    return AdGap.imageFormat;
  }
  if (image.bytes.lengthInBytes > 8192 * 1024) return AdGap.imageSize;
  return null;
}
