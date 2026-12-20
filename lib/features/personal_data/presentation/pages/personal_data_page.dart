import 'package:flutter/material.dart';
import 'package:portfolio_mobile/shared/widgets/feature_placeholder_page.dart';

class PersonalDataPage extends StatelessWidget {
  const PersonalDataPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Personal Data',
      subtitle: 'Kelola informasi profil portfolio lu.',
      message: 'Profile management siap dikembangkan.',
      icon: Icons.person_outline_rounded,
    );
  }
}
