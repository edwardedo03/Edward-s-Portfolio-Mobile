import 'package:flutter/material.dart';
import 'package:portfolio_mobile/core/session/session_events.dart';
import 'package:portfolio_mobile/features/auth/presentation/pages/auth_gate.dart';
import 'package:portfolio_mobile/features/auth/presentation/pages/login_page.dart';

import '../features/dashboard/presentation/pages/dashboard_page.dart';
import 'theme/app_theme.dart';

class PortfolioAdminApp extends StatelessWidget {
  const PortfolioAdminApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Edward's Portfolio Admin",
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: rootMessengerKey,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}
