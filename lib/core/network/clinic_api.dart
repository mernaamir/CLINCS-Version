import 'package:dio/dio.dart';
import 'package:urclinic_clinic_app/core/error/app_exception.dart';
import 'package:urclinic_clinic_app/core/logging/app_logger.dart';
import 'package:urclinic_clinic_app/core/network/api_session.dart';

/// Sends clinic requests with the current credential and normalizes failures
/// before they reach a repository's guard.
final class ClinicApi {
  const ClinicApi(this._dio, this._session);

  final Dio _dio;
  final ApiSession _session;

  Future<T?> request<T>(
    String path, {
    required String method,
    bool authenticated = true,
    bool expireOnUnauthorized = true,
    Object? data,
    String? idempotencyKey,
  }) async {
    final credential = authenticated ? _session.credential : null;
    if (authenticated && credential == null) {
      throw const ApiException(statusCode: 401);
    }
    try {
      final response = await _dio.request<T>(
        path,
        data: data,
        options: Options(
          method: method,
          followRedirects: false,
          headers: {
            if (credential != null)
              'Authorization': 'Bearer ${credential.token}',
            'Idempotency-Key': ?idempotencyKey,
          },
        ),
      );
      return response.data;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401 && credential != null && expireOnUnauthorized) {
        try {
          await _session.expire(credential);
        } on Exception {
          AppLogger.warning('Could not remove the expired clinic credential.');
        }
      }
      if (status == null) throw const NetworkException();

      final body = error.response?.data;
      final fields = <String, List<String>>{};
      String? message;
      if (body is Map<String, Object?>) {
        final value = body['message'];
        if (value is String) message = value;
        final errors = body['errors'];
        if (errors is Map<String, Object?>) {
          for (final entry in errors.entries) {
            if (entry.value case final List<Object?> values) {
              fields[entry.key] = values.whereType<String>().toList();
            }
          }
        }
      }
      throw ApiException(
        statusCode: status,
        message: message,
        fieldCodes: fields,
      );
    }
  }
}
