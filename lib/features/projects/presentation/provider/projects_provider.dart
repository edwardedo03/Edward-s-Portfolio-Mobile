import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:portfolio_mobile/core/network/api_client.dart';
import 'package:portfolio_mobile/features/projects/data/models/project.dart';
import 'package:portfolio_mobile/features/projects/data/repositories/projects_repository.dart';

final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) {
  final dio = ref.watch(dioProvider);

  return ProjectsRepository(dio);
});

final projectsProvider = FutureProvider<List<Project>>((ref) async {
  final repository = ref.watch(projectsRepositoryProvider);

  return repository.getProjects();
});
