import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio_mobile/app/app.dart';

void main() {
  runApp(
      const ProviderScope(
        child: PortfolioAdminApp(),
      )
  );
}
