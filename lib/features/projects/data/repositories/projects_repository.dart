import 'package:dio/dio.dart';

import 'dart:io';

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

  Future<Project> createProject({
    // {} di parameter artinya ketika manggil function harus sebutin nama parameternya juga
    required String
    projectName, // required artinya wajib isi ketika panggil function
    String? category,
    String? description,
    String? startDate,
    String? finishedDate,
    String? githubRepositoryUrl,
  }) async {
    final response = await _dio.post(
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
    if (response.data is! Map || (response.data as Map)['id'] == null) {
      throw const FormatException(
        'Project was created, but the response did not include its ID.',
      );
    }
    return Project.fromJson(Map<String, dynamic>.from(response.data as Map));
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

  Future<List<ProjectImage>> getProjectImages(String projectId) async {
    final response = await _dio.get('/api/projects/$projectId/images');
    return (response.data as List<dynamic>)
        .map(
          (image) =>
              ProjectImage.fromJson(Map<String, dynamic>.from(image as Map)),
        )
        .toList();
  }

  Future<ProjectImage> uploadProjectImage(String projectId, File file) async {
    final extension = file.path.split('.').last.toLowerCase();
    final subtype = switch (extension) {
      'jpg' || 'jpeg' => 'jpeg',
      'png' => 'png',
      'webp' => 'webp',
      _ => throw const FormatException('Unsupported image format.'),
    };
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        contentType: DioMediaType('image', subtype),
      ),
    });
    final response = await _dio.post(
      '/api/projects/$projectId/images/upload',
      data: formData,
    );
    return ProjectImage.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<void> deleteProjectImage(String projectId, String imageId) async {
    await _dio.delete('/api/projects/$projectId/images/$imageId');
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
