import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _kSessionTokenKey = 'pos_session_token';

final sessionStorageProvider = Provider<SessionTokenStorage>((ref) {
  return const SessionTokenStorage(FlutterSecureStorage());
});

class SessionTokenStorage {
  const SessionTokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  Future<String?> readToken() => _storage.read(key: _kSessionTokenKey);

  Future<void> writeToken(String token) =>
      _storage.write(key: _kSessionTokenKey, value: token);

  Future<void> clearToken() => _storage.delete(key: _kSessionTokenKey);
}
