import 'dart:io';

import 'package:dio/dio.dart';
import 'package:portfolio_mobile/features/certificates/data/models/certificate.dart';

class CertificatesRepository {
  CertificatesRepository(this._dio);

  final Dio _dio;

  Future<List<Certificate>> getCertificates() async {
    final response = await _dio.get('/api/certificates');
    return (response.data as List<dynamic>)
        .map(
          (item) =>
              Certificate.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<Certificate> getCertificate(String id) async {
    final response = await _dio.get('/api/certificates/$id');
    return Certificate.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<Certificate> createCertificate(Certificate certificate) async {
    final response = await _dio.post(
      '/api/certificates',
      data: certificate.toJson(),
    );
    if (response.data is! Map || (response.data as Map)['id'] == null) {
      throw const FormatException(
        'Certificate was created, but the response did not include its ID.',
      );
    }
    return Certificate.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<Certificate> updateCertificate(Certificate certificate) async {
    final response = await _dio.patch(
      '/api/certificates/${certificate.id}',
      data: certificate.toJson(),
    );
    return Certificate.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<void> deleteCertificate(String id) async {
    await _dio.delete('/api/certificates/$id');
  }

  Future<List<CertificateImage>> getImages(String certificateId) async {
    final response = await _dio.get('/api/certificates/$certificateId/images');
    return (response.data as List<dynamic>)
        .map(
          (item) =>
              CertificateImage.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<CertificateImage> uploadImage(String certificateId, File file) async {
    final extension = file.path.split('.').last.toLowerCase();
    final subtype = switch (extension) {
      'jpg' || 'jpeg' => 'jpeg',
      'png' => 'png',
      'webp' => 'webp',
      _ => throw const FormatException('Unsupported image format.'),
    };
    final response = await _dio.post(
      '/api/certificates/$certificateId/images/upload',
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          contentType: DioMediaType('image', subtype),
        ),
      }),
    );
    return CertificateImage.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }

  Future<void> deleteImage(String certificateId, String imageId) async {
    await _dio.delete('/api/certificates/$certificateId/images/$imageId');
  }
}
