import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// tempat kelola function tentang token
class TokenStorage {
  // Membuat satu instance FlutterSecureStorage.
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _accessTokenKey = 'access_token';

  // Menyimpan JWT access token.
  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _accessTokenKey, value: token);
  }

  // Mengambil JWT yang sudah tersimpan.
  Future<String?> readAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  // Memeriksa apakah token tersedia.
  Future<bool> hasAccessToken() async {
    final token = await readAccessToken();

    return token != null && token.isNotEmpty;
  }

  // Menghapus token ketika logout.
  Future<void> deleteAccessToken() async {
    await _storage.delete(key: _accessTokenKey);
  }
}
