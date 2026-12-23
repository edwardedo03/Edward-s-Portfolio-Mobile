import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio_mobile/core/storage/token_storage.dart';
import 'package:portfolio_mobile/core/session/session_events.dart';

import '../config/app_config.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

// ini jalur koneksi dari backend ke flutter
final dioProvider = Provider<Dio>((ref) {
  // bikin 1 konfigurasi yang bisa di pake berulang kali

  final tokenStorage = ref.watch(tokenStorageProvider);
  final sessionEvents = ref.watch(sessionEventsProvider);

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
        final isLoginRequest = options.uri.path == '/api/auth/login'; // apakah request yg dikirim adalah login? (ini jawabannya boolean (true or false))

        if (isLoginRequest) {
          // jika true
          options.headers.remove('Authorization'); // remove header karena ga butuh token buat login, justru login biar dapet token
          options.headers.remove('authorization');

          handler.next(options); // "Konfigurasi request sudah selesai, silakan lanjutkan proses pengiriman request."
          return;
        }

        final token = await tokenStorage
            .readAccessToken(); // Interceptor membaca access token

        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] =
              'Bearer $token'; // kemudian menambahkan header:
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final request = error.requestOptions;
        final authorization =
            request.headers['Authorization'] ??
            request.headers['authorization'];
        final isLoginRequest =
            request.method.toUpperCase() == 'POST' &&
            request.uri.path == '/api/auth/login';
        if (error.response?.statusCode == 401 &&
            authorization is String &&
            authorization.startsWith('Bearer ') &&
            !isLoginRequest) {
          await sessionEvents.invalidateIfCurrent(
            authorization.substring('Bearer '.length),
          );
        }
        handler.next(error);
      },
    ),
  );

  return dio;
});
