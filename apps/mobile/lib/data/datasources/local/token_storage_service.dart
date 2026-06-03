import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorageService {
  const TokenStorageService({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : this._(storage);

  const TokenStorageService._(this._storage);

  static const _authTokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  Future<String?> readToken() => _storage.read(key: _authTokenKey);

  Future<void> saveToken(String token) =>
      _storage.write(key: _authTokenKey, value: token);

  Future<void> clearToken() => _storage.delete(key: _authTokenKey);
}
