import 'package:dio/dio.dart';

import 'package:portfolio_mobile/features/projects/data/models/project.dart';

class ProjectsRepository {
  final Dio _dio;

  ProjectsRepository(this._dio);

  Future<List<Project>> getProjects() async {
    final response = await _dio.get('/api/projects');

    final data = response.data as List<dynamic>;

    return data
        .map((item) => Project.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
