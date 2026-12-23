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

    // Menyimpan token secara aman.
    await _tokenStorage.saveAccessToken(token);
  }

  // Proses logout.
  Future<void> logout() async {
    // function logout
    await _tokenStorage.deleteAccessToken(); // logout = delete token
  }
}
