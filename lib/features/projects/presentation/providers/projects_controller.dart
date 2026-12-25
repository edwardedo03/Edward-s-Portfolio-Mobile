import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio_mobile/features/projects/data/models/project.dart';
import 'package:portfolio_mobile/features/projects/presentation/providers/projects_provider.dart';

final projectControllerProvider = // ini yg menjadi penghubung ke ui depan
AsyncNotifierProvider<ProjectsController, void>(
  ProjectsController.new,
);

class ProjectsController extends AsyncNotifier<void> {
  // AsyncNotifier membutuhkan implementasi build()
  @override
  Future<void> build() async {}

  Future<Project?> createProject({
    // function create project
    required String projectName,
    String? category,
    String? description,
    String? startDate,
    String? finishedDate,
    String? githubRepositoryUrl,
  }) async {
    state = const AsyncLoading<void>(); // loading dulu untuk ngasih kabar

    try {
      final repository = ref.read(projectsRepositoryProvider); // supaya halaman Create Project nantinya bisa mengambil Controller menggunakan

      final project = await repository.createProject(
        projectName: projectName,
        category: category,
        description: description,
        startDate: startDate,
        finishedDate: finishedDate,
        githubRepositoryUrl: githubRepositoryUrl,
      );

      ref.invalidate(projectsProvider); // Meminta daftar Projects diperbarui.

      state = const AsyncData<void>(null); // success

      return project;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);

      return null;
    }
  }

  Future<bool> updateProject({
    required String id,
    required String projectName,
    String? category,
    String? description,
    String? startDate,
    String? finishedDate,
    String? githubRepositoryUrl,
  }) async {
    state = const AsyncLoading<void>();

    try {
      final repository = ref.read(projectsRepositoryProvider);
      await repository.updateProject(
        id: id,
        projectName: projectName,
        category: category,
        description: description,
        startDate: startDate,
        finishedDate: finishedDate,
        githubRepositoryUrl: githubRepositoryUrl,
      );

      ref.invalidate(projectsProvider);

      state = const AsyncData<void>(null);

      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);

      return false;
    }
  }

  Future<bool> deleteProject(String id) async {
    state = const AsyncLoading<void>();

    try {
      final repository = ref.read(projectsRepositoryProvider);
      await repository.deleteProject(id);

      ref.invalidate(projectsProvider);

      state = const AsyncData<void>(null);

      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);

      return false;
    }
  }

  Future<ProjectImage> uploadProjectImage(String projectId, File file) {
    return ref
        .read(projectsRepositoryProvider)
        .uploadProjectImage(projectId, file);
  }

  Future<void> deleteProjectImage(String projectId, String imageId) {
    return ref
        .read(projectsRepositoryProvider)
        .deleteProjectImage(projectId, imageId);
  }
}
