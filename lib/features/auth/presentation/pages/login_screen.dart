import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:portfolio_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:portfolio_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:portfolio_mobile/features/dashboard/presentation/pages/dashboard_page.dart';

// penghubung login page dengan auth controller
// ini ngurus ketika admin baru saja login
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  String _getErrorMessage(Object error) {
    // error response
    if (error is DioException) {
      final statusCode = error.response?.statusCode;

      if (statusCode == 401) {
        return 'Email atau password salah.';
      }

      if (statusCode == 429) {
        return 'Terlalu banyak percobaan login. Coba lagi nanti.';
      }

      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'Tidak dapat terhubung ke server. Periksa koneksi.';
      }

      return 'Terjadi kesalahan ketika menghubungi server.';
    }

    if (error is FormatException) {
      return error.message;
    }

    return 'Login gagal. Silakan coba kembali.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mengawasi state authentication.
    final authState = ref.watch(authControllerProvider);

    // Mengambil pesan error jika login gagal.
    final errorMessage = authState.hasError
        ? _getErrorMessage(authState.error!)
        : null;

    return LoginPage(
      // login page di panggil disini
      isLoading: authState.isLoading,
      errorMessage: errorMessage,

      // ini proses isi onLogin
      onLogin: (email, password) async {
        // Memanggil proses login pada AuthController.
        final success = await ref
            .read(authControllerProvider.notifier) // Ambil AuthController,
            .login(email, password); // lalu minta dia menjalankan proses login menggunakan email dan password tadi.

        // Jangan melanjutkan jika login gagal.
        if (!success || !context.mounted) return; // !context.mounted: halaman LoginScreen sudah tidak aktif di widget tree.

        // Jika berhasil, buka Dashboard.
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const DashboardPage()), // Artinya halaman LoginScreen digantikan DashboardPage.
        );
      },
    );
  }
}
