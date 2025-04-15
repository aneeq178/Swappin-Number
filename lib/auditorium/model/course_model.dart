class CourseFile {
  final String title;
  final String url;

  CourseFile({
    required this.title,
    required this.url,
  });

  factory CourseFile.fromMap(Map<String, dynamic> data) {
    return CourseFile(
      title: data['title'] ?? '',
      url: data['url'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'url': url,
    };
  }
}

class CourseModel {
  final String id;
  final String title;
  final String description;
  final List<CourseFile> files;
  final String thumbnailUrl;
  final bool isPurchased;

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.files,
    required this.thumbnailUrl,
    required this.isPurchased,
  });

  factory CourseModel.fromFirestore(Map<String, dynamic> data, String id) {
    return CourseModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      files: (data['files'] as List<dynamic>? ?? [])
          .map((file) => CourseFile.fromMap(file as Map<String, dynamic>))
          .toList(),
      thumbnailUrl: data['thumbnailUrl'] ?? '',
      isPurchased: data['isPurchased'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'files': files.map((file) => file.toMap()).toList(),
      'thumbnailUrl': thumbnailUrl,
      'isPurchased': isPurchased,
    };
  }
}
