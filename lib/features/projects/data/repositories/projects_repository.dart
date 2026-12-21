import 'package:dio/dio.dart';

import 'package:portfolio_mobile/features/projects/data/models/project.dart';

// gimana app ambil dan kelola data
class ProjectsRepository {
  final Dio _dio;

  ProjectsRepository(this._dio); // constructor

  // future adalah fucntion asynchronus, disini artinya getProjects() akan mendapat List dari projects tapi nunggu proses get dari API selesai (tersedia nanti)
  Future<List<Project>> getProjects() async {
    // ini function get
    final response = await _dio.get('/api/projects'); // ambil endpoint, hasilnya masih json

    // dynamic berarti tipe elemen di dalam list belum dibatasi secara spesifik pada tahap ini.
    final data =
        response.data as List<dynamic>; // semua projects di simpen dalam list

    return data // di kembalikan dalam bentuk list juga
        .map((item) => Project.fromJson(Map<String, dynamic>.from(item as Map))) // pake model
        .toList();
  }
}
