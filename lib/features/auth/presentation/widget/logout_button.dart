import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio_mobile/app/theme/app_colors.dart';
import 'package:portfolio_mobile/features/auth/presentation/providers/auth_provider.dart';

class LogoutButton extends ConsumerWidget {
  const LogoutButton({super.key});

  // BuildContext adalah objek yang mewakili posisi sebuah Widget di dalam widget tree Flutter.
  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Logout',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          content: const Text('Are you sure, you want to logout?'),
          actions: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext, false);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.foreground,
                        foregroundColor: AppColors.surface,
                        disabledBackgroundColor: AppColors.foreground.withValues(
                          alpha: 0.4,
                        ),
                        disabledForegroundColor: Colors.white70,
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext, true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade900,
                        foregroundColor: AppColors.surface,
                        disabledBackgroundColor: Colors.red.withValues(
                          alpha: 0.4,
                        ),
                        disabledForegroundColor: Colors.white70,
                      ),
                      child: const Text(
                        'Logout',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    // !context.mounted = Kalau widget sudah tidak aktif, hentikan function ini. Jangan lanjutkan penggunaan context.

    final success = await ref
        .read(authControllerProvider.notifier)
        .logout(); // notifier bawaan dari riverpod
    // ref.read(authControllerProvider.notifier ngambil controller (login logout)

    if (success) {
      ref.invalidate(authSessionProvider);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(('Logout failed, try again'))),
      );
    }
  }

  // build means Tampilan apa yang harus dibuat oleh widget ini?
  // contoh: Ketika Flutter membutuhkan tampilan MyPage, jalankan build(), lalu kembalikan Widget Scaffold.
  // Widget: jenis hasil yang dikembalikan, karena semua tampilan di flutter dibuat oleh widget
  // build: nama method.
  // BuildContext context: parameter yang diberikan Flutter.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ini dijalankan saat app memanggil LogoutButton, kemudian ini memanggil _handleLogout
    final authState = ref.watch(
      authControllerProvider,
    ); // ngambil state (loading, data, atau error)

    return TextButton.icon(
      onPressed: authState.isLoading ? null : () => _handleLogout(context, ref),
      // panggil function handle logout nya
      icon: const Icon(Icons.logout_rounded),
      label: const Text('Logout'),
      style: TextButton.styleFrom(foregroundColor: Colors.red),
    );
  }
}
