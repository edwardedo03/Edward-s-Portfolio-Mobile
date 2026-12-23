import 'package:dio/dio.dart';

import 'package:portfolio_mobile/core/storage/token_storage.dart';

// repository itu bagaimana data di kelola

class AuthRepository {
  // butuh dio dan token storage untuk ngirim email/password dan nyimpen token
  final Dio _dio;
  final TokenStorage _tokenStorage;

  AuthRepository({
    required Dio dio,
    required TokenStorage tokenStorage,
  }) // constructor
  : _dio = dio,
       _tokenStorage = tokenStorage;

  // Proses login admin.
  Future<void> login(String email, String password) async {
    // function login
    // Mengirim email dan password ke backend.
    final response = await _dio.post(
      '/api/auth/login',
      data: {'email': email, 'password': password}, // dikirim dalam bentuk json
    );

    // Mengubah response menjadi Map.
    final data = Map<String, dynamic>.from(response.data as Map);
    // contoh response: {
    //   "accessToken": "eyJhbGciOiJIUzI1NiIs...",
    //   "tokenType": "Bearer",
    //   "expiresIn": "..."
    // }

    // Mengambil access token aja dari response.
    final token = data['accessToken'] as String?;

    if (token == null || token.isEmpty) {
      // kalo ga ada tokennya
      throw const FormatException(
        'Access token tidak ditemukan dalam response.',
      );
    }

    final expiresInValue =
        data['expiresIn']; // ambil data expires in (masih mentah)
    final expiresIn = _parseExpiresIn(
      expiresInValue,
    ); // data expires in udah di parse
    if (expiresIn == null || expiresIn <= 0) {
      // ini kalo di return ga ada
      throw const FormatException('Masa berlaku token tidak valid.');
    }

    await _tokenStorage.saveSession(
      // di save dulu
      token,
      DateTime.now().add(Duration(seconds: expiresIn)),
    );
  }

  int? _parseExpiresIn(Object? value) {
    if (value is int) return value;
    if (value is num && value.isFinite && value == value.roundToDouble()) {
      return value.toInt();
    }
    if (value is! String) return null;
    final match = RegExp(
      r'^\s*(\d+)\s*([smhd]?)\s*$',
      caseSensitive: false,
    ).firstMatch(value);
    if (match == null) return null;
    final amount = int.tryParse(match.group(1)!);
    final multiplier = switch (match.group(2)!.toLowerCase()) {
      'm' => 60,
      'h' => 3600,
      'd' => 86400,
      _ => 1,
    };
    if (amount == null || amount > 2147483647 ~/ multiplier) return null;
    return amount * multiplier;
  }

  // Proses logout.
  Future<void> logout() async {
    // function logout
    await _tokenStorage.deleteAccessToken(); // logout = delete token
  }
}
