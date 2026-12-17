import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:urclinic_clinic_app/core/network/api_session.dart';
import 'package:urclinic_clinic_app/core/network/clinic_api.dart';

/// Answers Dio requests in tests and records the paths asked.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.respond);

  FutureOr<ResponseBody> Function(RequestOptions) respond;
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.path);
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

/// A JSON answer with [status].
ResponseBody jsonResponse(int status, Map<String, Object?> data) =>
    ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

/// An empty answer, such as 204.
ResponseBody emptyResponse([int status = 204]) =>
    ResponseBody.fromString('', status);

/// A signed-in [ClinicApi] whose requests [adapter] answers.
Future<(ClinicApi, ApiSession)> signedInApi(FakeHttpAdapter adapter) async {
  FlutterSecureStorage.setMockInitialValues({});
  final session = ApiSession(
    const FlutterSecureStorage(),
    baseUrl: 'https://api.test',
  );
  await session.start('token');
  final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
    ..httpClientAdapter = adapter;
  return (ClinicApi(dio, session), session);
}
