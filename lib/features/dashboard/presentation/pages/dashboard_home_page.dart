import 'package:flutter/material.dart';
import 'package:portfolio_mobile/features/auth/presentation/widget/logout_button.dart';

import '../../../../app/theme/app_colors.dart';

class DashboardHomePage extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardHomePage({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(bottom: 10),
                        child: Text(
                          "MINGGU, 20 DESEMBER 2026",
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.01,
                          ),
                        ),
                      ),
                      Container(
                        width: 200,
                        child: const Text(
                          'Selamat Pagi, Edward.',
                          maxLines: 2,
                          style: TextStyle(
                            color: AppColors.foreground,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) {
                        return Dialog(
                          backgroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(15, 20, 15, 10),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              // Tinggi kartu mengikuti isi
                              children: [
                                const CircleAvatar(
                                  radius: 28,
                                  backgroundColor: AppColors.soft,
                                  child: Text(
                                    'EH',
                                    style: TextStyle(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Edward Hutauruk',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.foreground,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Admin Panel',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const Divider(),
                                const SizedBox(height: 12),
                                LogoutButton(),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                  child: CircleAvatar(
                    radius: 23,
                    backgroundColor: AppColors.soft,
                    child: const Text(
                      'EH',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              children: const [
                Expanded(
                  child: _OverviewCard(
                    title: 'Projects',
                    value: '0',
                    icon: Icons.folder_outlined,
                    backgroundColor: AppColors.foreground,
                    iconColor: AppColors.surface,
                    textColor: AppColors.surface,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _OverviewCard(
                    title: 'Certificates',
                    value: '0',
                    icon: Icons.workspace_premium_outlined,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  flex: 7,
                  child: _QuickActionCard(
                    title: ' Add Projects',
                    icon: Icons.add,
                    onTap: () => onNavigate(1),
                    backgroundColor: AppColors.foreground,
                    iconColor: AppColors.surface,
                    textColor: AppColors.surface,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 6,
                  child: _QuickActionCard(
                    title: 'Certificates',
                    icon: Icons.add,
                    onTap: () => onNavigate(2),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Recent content
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              // crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'New Projects',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigate(1),
                  child: const Text(
                    'View All',
                    style: TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.dashboard_customize_outlined,
                    size: 32,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Data akan ditampilkan di sini',
                    style: TextStyle(
                      color: AppColors.foreground,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Hubungkan dashboard ke backend untuk melihat konten terbaru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.foreground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: AppColors.soft,
                    child: Text(
                      'EH',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Edward Hutauruk',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.surface,
                        ),
                      ),
                      Container(
                        width: 130,
                        child: Text(
                          'Mahasiswa Sistem - Informasi Atma Jaya',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.surface,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(width: 16),

                  TextButton(
                    onPressed: () => onNavigate(3),
                    child: Text(
                      'Kelola',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.soft,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // LogoutButton(),
          ],
        ),
      ),
    );
  }
}

// card

class _OverviewCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? textColor;

  const _OverviewCard({
    // constructor
    required this.title,
    required this.value,
    required this.icon,
    this.backgroundColor,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      color: backgroundColor ?? AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          // isi container
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: iconColor ?? AppColors.primary), // icon
            const SizedBox(height: 17), // space
            Text(
              // text
              value,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w700,
                color: textColor ?? AppColors.foreground,
              ),
            ),
            const SizedBox(height: 4), // space
            Text(
              // text
              title,
              style: TextStyle(
                fontSize: 12,
                color: textColor ?? AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? textColor;

  const _QuickActionCard({
    required this.title,
    required this.icon,
    required this.onTap,
    this.backgroundColor,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 4,
      color: backgroundColor ?? AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 25, color: iconColor ?? AppColors.primary),
              const SizedBox(width: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textColor ?? AppColors.foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
