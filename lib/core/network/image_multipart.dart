import 'package:dio/dio.dart';
import 'package:urclinic_clinic_app/core/media/image_upload.dart';

MultipartFile imageMultipart(ImageUpload image) {
  final mimeType = image.mimeType;
  return MultipartFile.fromBytes(
    image.bytes,
    filename: image.name,
    contentType: mimeType == null ? null : DioMediaType.parse(mimeType),
  );
}
