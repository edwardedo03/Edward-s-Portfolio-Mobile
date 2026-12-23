import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio_mobile/features/certificates/data/models/certificate.dart';
import 'package:portfolio_mobile/features/certificates/presentation/providers/certificates_provider.dart';

final certificatesControllerProvider =
    AsyncNotifierProvider<CertificatesController, void>(
      CertificatesController.new,
    );

class CertificatesController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> save(Certificate certificate, {required bool isNew}) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(certificatesRepositoryProvider);
      if (isNew) {
        await repository.createCertificate(certificate);
      } else {
        await repository.updateCertificate(certificate);
      }
      ref.invalidate(certificatesProvider);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<bool> delete(String id) async {
    state = const AsyncLoading();
    try {
      await ref.read(certificatesRepositoryProvider).deleteCertificate(id);
      ref.invalidate(certificatesProvider);
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<CertificateImage> uploadImage(String id, File file) {
    return ref.read(certificatesRepositoryProvider).uploadImage(id, file);
  }

  Future<void> deleteImage(String id, String imageId) {
    return ref.read(certificatesRepositoryProvider).deleteImage(id, imageId);
  }
}
