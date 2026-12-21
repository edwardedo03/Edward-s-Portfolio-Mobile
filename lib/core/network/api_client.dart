import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio_mobile/core/storage/token_storage.dart';

import '../config/app_config.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

// ini jalur koneksi dari backend ke flutter
final dioProvider = Provider<Dio>((ref) {
  // bikin 1 konfigurasi yang bisa di pake berulang kali

  final tokenStorage = ref.watch(tokenStorageProvider);

  final dio = Dio(
    // Dio adalah http client untuk ngirim request
    BaseOptions(
      // BaseOption configuration default request
      baseUrl: AppConfig.apiBaseUrl,
      // alamat url backend
      connectTimeout: const Duration(seconds: 10),
      // batas waktu bikin koneksi
      receiveTimeout: const Duration(seconds: 15),
      // batas waktu nerima respon
      sendTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      // interceptor adalah pemeriksaan yang dilakukan setiap kali Dio akan mengirim request, supaya setiap api ga ditulisin lagi header dan tokennya
      onRequest: (options, handler) async {
        final token = await tokenStorage
            .readAccessToken(); // Interceptor membaca access token

        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] =
              'Bearer $token'; // kemudian menambahkan header:
        }
        handler.next(options);
      },
    ),
  );

  return dio;
});
