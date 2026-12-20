import 'package:flutter/material.dart';
import 'package:portfolio_mobile/shared/widgets/feature_placeholder_page.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const FeaturePlaceholderPage(
      title: 'Projects',
      subtitle: 'Kelola semua project portfolio lu.',
      message: 'Project management siap dikembangkan.',
      icon: Icons.folder_outlined,
    );
  }
}
