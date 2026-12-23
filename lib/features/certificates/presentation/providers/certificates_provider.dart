import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio_mobile/core/network/api_client.dart';
import 'package:portfolio_mobile/features/certificates/data/models/certificate.dart';
import 'package:portfolio_mobile/features/certificates/data/repositories/certificates_repository.dart';

final certificatesRepositoryProvider = Provider<CertificatesRepository>((ref) {
  return CertificatesRepository(ref.watch(dioProvider));
});

final certificatesProvider = FutureProvider<List<Certificate>>((ref) {
  return ref.watch(certificatesRepositoryProvider).getCertificates();
});

final certificateImagesProvider =
    FutureProvider.family<List<CertificateImage>, String>((ref, id) {
      return ref.watch(certificatesRepositoryProvider).getImages(id);
    });
