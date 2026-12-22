import 'package:flutter/material.dart';
import 'package:portfolio_mobile/features/auth/presentation/widget/logout_button.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../features/projects//presentation/pages/projects_page.dart';
import '../../../../features/certificates/presentation/pages/certificates_page.dart';
import '../../../../features/personal_data//presentation/pages/personal_data_page.dart';
import 'dashboard_home_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    // ini bisa dibilang kayak fragment di java android,
    // di dashboard page jadi main activity untuk navbar, atasnya akan ganti sesuai page yang dipilih
    DashboardHomePage(onNavigate: _navigateTo),
    const ProjectsPage(),
    const CertificatesPage(),
    const PersonalDataPage(),
  ];

  void _navigateTo(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _navigateTo,
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.soft,
        elevation: 0,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder_rounded),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.workspace_premium_outlined),
            selectedIcon: Icon(Icons.workspace_premium_rounded),
            label: 'Certificates',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
