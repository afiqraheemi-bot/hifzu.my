import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class TokenStorage {
  Future<String?> readAccessToken();
  Future<void> writeAccessToken(String token);
  Future<void> clearAccessToken();
  Future<String?> readSelectedChildId();
  Future<void> writeSelectedChildId(String id);
  Future<void> clearSelectedChildId();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage(this._storage);

  static const _accessTokenKey = 'access_token';
  static const _selectedChildIdKey = 'selected_child_id';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  @override
  Future<void> writeAccessToken(String token) =>
      _storage.write(key: _accessTokenKey, value: token);

  @override
  Future<void> clearAccessToken() => _storage.delete(key: _accessTokenKey);

  @override
  Future<String?> readSelectedChildId() =>
      _storage.read(key: _selectedChildIdKey);

  @override
  Future<void> writeSelectedChildId(String id) =>
      _storage.write(key: _selectedChildIdKey, value: id);

  @override
  Future<void> clearSelectedChildId() =>
      _storage.delete(key: _selectedChildIdKey);
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return SecureTokenStorage(FlutterSecureStorage());
});
