import 'package:flutter/material.dart';
import 'package:portfolio_mobile/shared/widgets/feature_placeholder_page.dart';

class CertificatesPage extends StatelessWidget {
  const CertificatesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Certificates',
      subtitle: 'Kelola sertifikat dan pencapaian lu.',
      message: 'Certificate management siap dikembangkan.',
      icon: Icons.workspace_premium_outlined,
    );
  }
}
