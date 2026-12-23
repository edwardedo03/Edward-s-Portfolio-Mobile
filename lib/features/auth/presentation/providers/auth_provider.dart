import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:portfolio_mobile/core/network/api_client.dart';
import 'package:portfolio_mobile/features/auth/data/repositories/auth_repository.dart';

// Menyediakan AuthRepository.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  // intinya ini ngejalanin auth repository dan melengkapinya dengan dio dan token storage
  final dio = ref.watch(dioProvider);
  final tokenStorage = ref.watch(tokenStorageProvider);

  return AuthRepository(dio: dio, tokenStorage: tokenStorage); // untuk ngirim email dan password butuh Dio sebagai media ke backend, dan untuk simpen access token hasilnya butuh TokenStorage (saveAccessToken)
});

// Mengelola state proses authentication.
final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  // mengatur proses/urutan login logout
  // AsyncNotifierProvider memungkinkan kita membuat controller yang punya beberapa fungsi untuk mengubah state.
  AuthController.new,
  // Provider ini memberi dua hal:
  // 1. State yang sedang dikelola Controller.
  // 2. Object Controller yang memiliki function login() dan logout().
);

// Memeriksa apakah access token tersedia saat pertama kali dibuka
final authSessionProvider = FutureProvider<bool>((ref) async {
  // returnnya nunggu proses selesai dan nghasilin boolean (true or false)
  final tokenStorage = ref.watch(tokenStorageProvider);

  return tokenStorage
      .isSessionValid(); // ambil fungsi cek session masih valid ga
});

// =====================================================================

class AuthController extends AsyncNotifier<void> {
  // pengelola proses login logout
  // AsyncNotifier untuk =
  // - Menggunakan state.
  // - Menggunakan ref.
  // - Mendefinisikan build().
  // - Mengelola state asynchronous.

  // void artinya ga butuh data dengan tipe tertentu
  @override
  Future<void> build() async {
    // Belum ada proses yang perlu dijalankan saat inisialisasi.
  }

  Future<bool> login(String email, String password) async {
    // ngasih urutan login
    // Menandakan proses login sedang berjalan.
    state = const AsyncLoading<void>();

    try {
      final repository = ref.read(
        authRepositoryProvider,
      ); // ambil auth repository

      await repository.login(email, password); // pake function login

      // Login berhasil.
      state = const AsyncData<void>(null);

      return true;
    } catch (error, stackTrace) {
      // Login gagal.
      state = AsyncError<void>(error, stackTrace);

      return false;
    }
  }

  // AsyncLoading, AsyncData, dan AsyncError adalah tiga kondisi yang bisa dimiliki oleh sebuah AsyncValue di Riverpod
  // tahu aplikasi sedang berada dalam kondisi apa.

  Future<bool> logout() async {
    // ngasih urutan logout
    state = const AsyncLoading<void>();

    try {
      final repository = ref.read(
        authRepositoryProvider,
      ); // ambil auth repository

      await repository.logout(); // pake function logout

      state = const AsyncData<void>(null);

      return true;
    } catch (error, stackTrace) {
      state = AsyncError<void>(error, stackTrace);

      return false;
    }
  }
}
