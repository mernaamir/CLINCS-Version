import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final class ApiCredential {
  ApiCredential(this.token);

  final String token;
}

/// Owns the bearer credential and serializes changes to its persisted value.
final class ApiSession {
  ApiSession(this._storage, {required String baseUrl})
    : _storageKey = 'clinic_session:$baseUrl';

  final FlutterSecureStorage _storage;
  final String _storageKey;
  final _expired = StreamController<void>.broadcast();
  Future<void> _storageChanges = Future.value();
  ApiCredential? _credential;
  int _revision = 0;

  ApiCredential? get credential => _credential;
  Stream<void> get expired => _expired.stream;

  Future<void> restore() async {
    final token = await _storage.read(key: _storageKey);
    _credential = token == null || token.trim().isEmpty
        ? null
        : ApiCredential(token);
  }

  Future<void> start(String token) {
    final revision = ++_revision;
    return _updateStorage(() async {
      await _storage.write(key: _storageKey, value: token);
      if (_revision == revision) _credential = ApiCredential(token);
    });
  }

  Future<void> clear() {
    _revision++;
    _credential = null;
    return _updateStorage(() => _storage.delete(key: _storageKey));
  }

  Future<void> expire(ApiCredential rejected) async {
    // A delayed response from an earlier login cannot revoke a newer one.
    if (!identical(_credential, rejected)) return;
    final deletion = clear();
    _expired.add(null);
    await deletion;
  }

  Future<void> _updateStorage(Future<void> Function() change) {
    final operation = _storageChanges.then((_) => change());
    _storageChanges = operation.then<void>((_) {}, onError: (Object _) {});
    return operation;
  }

  Future<void> close() async {
    await _storageChanges;
    await _expired.close();
  }
}
