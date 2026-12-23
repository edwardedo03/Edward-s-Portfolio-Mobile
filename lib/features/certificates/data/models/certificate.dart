class Certificate {
  const Certificate({
    required this.id,
    this.createdAt,
    this.certificateName,
    this.category,
    this.certificateAuthority,
    this.dateObtained,
    this.credentialUrl,
    this.images = const [],
  });

  final String id;
  final DateTime? createdAt;
  final String? certificateName;
  final String? category;
  final String? certificateAuthority;
  final DateTime? dateObtained;
  final String? credentialUrl;
  final List<CertificateImage> images;

  factory Certificate.fromJson(Map<String, dynamic> json) => Certificate(
    id: json['id'].toString(),
    createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
    certificateName: json['certificateName'] as String?,
    category: json['category'] as String?,
    certificateAuthority: json['certificateAuthority'] as String?,
    dateObtained: DateTime.tryParse(json['dateObtained']?.toString() ?? ''),
    credentialUrl: json['credentialUrl'] as String?,
    images: (json['images'] as List<dynamic>? ?? [])
        .map(
          (item) =>
              CertificateImage.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'certificateName': certificateName,
    'category': category,
    'certificateAuthority': certificateAuthority,
    'dateObtained': dateObtained == null
        ? null
        : '${dateObtained!.year.toString().padLeft(4, '0')}-${dateObtained!.month.toString().padLeft(2, '0')}-${dateObtained!.day.toString().padLeft(2, '0')}',
    'credentialUrl': credentialUrl,
  };
}

class CertificateImage {
  const CertificateImage({required this.id, this.imageUrl, this.imageName});

  final String id;
  final String? imageUrl;
  final String? imageName;

  factory CertificateImage.fromJson(Map<String, dynamic> json) =>
      CertificateImage(
        id: json['id'].toString(),
        imageUrl: json['imageUrl'] as String?,
        imageName: json['imageName'] as String?,
      );
}
