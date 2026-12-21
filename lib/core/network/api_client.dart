import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';

// ini jalur koneksi dari backend ke flutter
final dioProvider = Provider<Dio>((ref) { // bikin 1 konfigurasi yang bisa di pake berulang kali
  return Dio( // Dio adalah http client untuk ngirim request
    BaseOptions( // BaseOption configuration default request
      baseUrl: AppConfig.apiBaseUrl, // alamat url backend
      connectTimeout: const Duration(seconds: 10), // batas waktu bikin koneksi
      receiveTimeout: const Duration(seconds: 15), // batas waktu nerima respon
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json'
      }
    )
  );
});