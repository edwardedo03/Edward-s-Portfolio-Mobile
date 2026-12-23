import 'package:dio/dio.dart';

import 'package:portfolio_mobile/features/projects/data/models/project.dart';

// gimana app ambil dan kelola data
class ProjectsRepository {
  final Dio _dio;

  ProjectsRepository(this._dio); // constructor

  // future adalah fucntion asynchronus, disini artinya getProjects() akan mendapat List dari projects tapi nunggu proses get dari API selesai (tersedia nanti)
  Future<List<Project>> getProjects() async {
    // ini function get
    final response = await _dio.get(
      '/api/projects',
    ); // ambil endpoint, hasilnya masih json

    // dynamic berarti tipe elemen di dalam list belum dibatasi secara spesifik pada tahap ini.
    final data =
        response.data as List<dynamic>; // semua projects di simpen dalam list

    return data // di kembalikan dalam bentuk list juga
        .map(
          (item) => Project.fromJson(Map<String, dynamic>.from(item as Map)),
        ) // pake model
        .toList();
  }

  Future<void> createProject({
    // {} di parameter artinya ketika manggil function harus sebutin nama parameternya juga
    required String
    projectName, // required artinya wajib isi ketika panggil function
    String? category,
    String? description,
    String? startDate,
    String? finishedDate,
    String? githubRepositoryUrl,
  }) async {
    await _dio.post(
      // ini post
      '/api/projects', // kemana endpointnya
      data: {
        // isi yg di kirim (post)
        'projectName': projectName
            .trim(), // trim itu hapus spasi di awal dan akhir
        'category': _normalizeOptionalText(category),
        'description': _normalizeOptionalText(description),
        'startDate': startDate,
        'finishedDate': finishedDate,
        'githubRepositoryUrl': _normalizeOptionalText(githubRepositoryUrl),
      },
    );
  }

  Future<void> updateProject({
    required String id,
    required String projectName,
    String? category,
    String? description,
    String? startDate,
    String? finishedDate,
    String? githubRepositoryUrl,
  }) async {
    await _dio.patch(
      '/api/projects/$id',
      data: {
        'projectName': projectName.trim(),
        'category': _normalizeOptionalText(category),
        'description': _normalizeOptionalText(description),
        'startDate': startDate,
        'finishedDate': finishedDate,
        'githubRepositoryUrl': _normalizeOptionalText(githubRepositoryUrl),
      },
    );
  }

  Future<void> deleteProject(String id) async {
    await _dio.delete('/api/projects/$id');
  }

  String? _normalizeOptionalText(String? value) {
    // ubah input kosong jadi null
    final trimmed = value?.trim();

    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
