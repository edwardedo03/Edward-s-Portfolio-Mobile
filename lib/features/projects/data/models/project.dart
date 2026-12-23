class Project {
  final String id;
  final String? projectName;
  final String? category;
  final String? description;
  final String? githubRepositoryUrl;
  final String? startDate;
  final String? finishedDate;
  final List<ProjectImage> images;

  const Project({
    // constructor
    required this.id,
    this.projectName,
    this.category,
    this.description,
    this.githubRepositoryUrl,
    this.startDate,
    this.finishedDate,
    this.images = const [],
  });

  // ngubah json dari backend menjadi object Project pake fromJson()
  // Ini adalah named factory constructor milik class Project. Constructor ini menerima data JSON dan menghasilkan sebuah object Project.
  factory Project.fromJson(Map<String, dynamic> json) {
    // Map<String, dynamic> artinya Map itu kan pasangan key:value, key nya String dan valuenya bebas
    return Project(
      id: json['id'].toString(),
      projectName:
          json['projectName']
              as String?, // maksud as String? boleh String, boleh null
      category: json['category'] as String?,
      description: json['description'] as String?,
      githubRepositoryUrl: json['githubRepositoryUrl'] as String?,
      startDate: json['startDate'] as String?,
      finishedDate: json['finishedDate'] as String?,
      images:
          (json['images'] as List<dynamic>? ?? []) // kalo ga ada jadi array kosong [], mastiin jadi bentuk list juga
              .map(
                (image) => ProjectImage.fromJson(
                  Map<String, dynamic>.from(image as Map),
                ),
              )
              .toList(),
    );
  }

  String? get thumbnailUrl {
    for (final image in images) {
      final url = image.imageUrl;

      if (url != null && url.isNotEmpty) {
        return url;
      }
    }
  }
}

class ProjectImage {
  final String id;
  final String? imageUrl;
  final String? imageName;

  const ProjectImage({required this.id, this.imageUrl, this.imageName});

  factory ProjectImage.fromJson(Map<String, dynamic> json) {
    return ProjectImage(
      id: json['id'].toString(),
      imageUrl: json['imageUrl'] as String?,
      imageName: json['imageName'] as String?,
    );
  }
}
