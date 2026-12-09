import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted key-value storage wrapper backed by [FlutterSecureStorage].
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  Future<String?> read(String key) => _storage.read(key: key);

  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<void> delete(String key) => _storage.delete(key: key);

  /// Reads [key] from secure storage, migrating once from legacy storage if needed.
  Future<String?> readOrMigrate({
    required String key,
    required Future<String?> Function() legacyRead,
    required Future<void> Function() legacyDelete,
  }) async {
    final secureValue = await _storage.read(key: key);
    if (secureValue != null) return secureValue;

    final legacyValue = await legacyRead();
    if (legacyValue == null) return null;

    await _storage.write(key: key, value: legacyValue);
    await legacyDelete();
    return legacyValue;
  }
}
