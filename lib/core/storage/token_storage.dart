import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// tempat kelola function tentang token
class TokenStorage {
  // Membuat satu instance FlutterSecureStorage.
  static const FlutterSecureStorage _storage =
      FlutterSecureStorage(); // ini secure storage dari flutter

  static const String _accessTokenKey = 'access_token';
  static const String _expiresAtKey = 'access_token_expires_at';

  // Menyimpan JWT access token.
  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _accessTokenKey, value: token);
  }

  Future<void> saveSession(String token, DateTime expiresAt) async {
    await _storage.write(
      key: _accessTokenKey,
      value: token,
    ); // simpen access token
    await _storage.write(
      key: _expiresAtKey, // simpen waktu expirenya
      value: expiresAt.millisecondsSinceEpoch.toString(),
    );
  }

  Future<DateTime?> readExpirationTime() async {
    // ini fungsi buat nentuin jam berapa akan expiry dari data expires in
    final value = await _storage.read(
      key: _expiresAtKey,
    ); // baca dari key dan akan ambil valuenya
    final milliseconds = value == null
        ? null
        : int.tryParse(value); // kalo ada nilainya di parsing
    return milliseconds == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(
            milliseconds,
          ); // jadiin format waktu
  }

  Future<bool> isSessionValid() async {
    final token = await readAccessToken();
    final expiresAt = await readExpirationTime();
    if (token != null &&
        token.isNotEmpty &&
        expiresAt != null &&
        expiresAt.isAfter(DateTime.now()))
      return true; // kalo expire masih setelah time saat ini, session valid? = true
    await deleteSession(); // kalo udah ngga, delete session
    return false; // return session valid? = false
  }

  Future<void> deleteSession() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _expiresAtKey);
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
    await deleteSession();
  }
}
