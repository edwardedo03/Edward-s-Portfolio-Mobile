import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:portfolio_mobile/app/theme/app_colors.dart';
import 'package:portfolio_mobile/features/auth/presentation/pages/login_screen.dart';
import 'package:portfolio_mobile/features/auth/presentation/providers/auth_provider.dart';
import 'package:portfolio_mobile/features/dashboard/presentation/pages/dashboard_page.dart';

// ngurus saat admin baru saja buka aplikasi
// intinya ngecek ada token apa ngga
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(
      authSessionProvider,
    ); // cek punya access token ga

    // session async ada loading, error dan data karena dia adalah AsyncValue<bool>, when nya adalah method AsyncValue
    return sessionAsync.when(
      // Sedang memeriksa token.
      loading: () {
        // tampilan loading
        return Scaffold(
          backgroundColor: AppColors.background,
          body: const Center(child: CircularProgressIndicator()),
        );
      },

      // Gagal memeriksa token.
      error: (error, stackTrace) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Gagal memeriksa sesi login.'),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    ref.invalidate(authSessionProvider);
                  },
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          ),
        );
      },

      // Hasil pemeriksaan token.
      data: (hasToken) {
        if (hasToken) {
          return const DashboardPage(); // kalo ada token langsung arahin dashboard
        }

        return const LoginScreen();
      },
    );
  }
}
