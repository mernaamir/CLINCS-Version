import 'dart:io';

import 'package:flutter/services.dart';

/// Reads assets straight from the package folder, synchronously, so fake
/// data sources answer inside a widget test's fake clock.
class DiskAssetBundle extends AssetBundle {
  DiskAssetBundle();

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(File(key).readAsBytesSync()));

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();

  @override
  Future<T> loadStructuredData<T>(
    String key,
    Future<T> Function(String value) parser,
  ) async => parser(await loadString(key));

  @override
  void evict(String key) {}
}
