import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:portfolio_mobile/core/network/api_client.dart';
import 'package:portfolio_mobile/features/projects/data/models/project.dart';
import 'package:portfolio_mobile/features/projects/data/repositories/projects_repository.dart';

// intinya providers ini cuma jalur antara api client dengan projects repository

final projectsRepositoryProvider = Provider<ProjectsRepository>((ref) {
  final dio = ref.watch(dioProvider); // ambil dio

  return ProjectsRepository(
    dio,
  ); // buat dan kembalikan objek project repository dengan menggunakan dio
});

// ref adalah alat komunikasi yang diberikan Riverpod kepada Provider.

final projectsProvider = FutureProvider<List<Project>>((ref) async {
  final repository = ref.watch(projectsRepositoryProvider); // ambil objek hasil dari providers yang pertama, baris ini sama aja kayak final repository = ProjectRepository(dio)

  return repository.getProjects(); // sehingga setelah punya objek yang di isi koneksi dio, kita bisa panggil get, dll
});

final projectImagesProvider = FutureProvider.family<List<ProjectImage>, String>(
  (ref, projectId) {
    final repository = ref.watch(projectsRepositoryProvider);
    return repository.getProjectImages(projectId);
  },
);
