import 'package:cloud_firestore/cloud_firestore.dart';

class IntroVideoModel {
  final String id;
  final DateTime createdAt;
  final String uploadedBy;
  final String videoUrl;

  IntroVideoModel({
    required this.id,
    required this.createdAt,
    required this.uploadedBy,
    required this.videoUrl,
  });

  factory IntroVideoModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return IntroVideoModel(
      id: doc.id,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      uploadedBy: data['uploadedBy'] ?? '',
      videoUrl: data['videoUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'createdAt': Timestamp.fromDate(createdAt),
      'uploadedBy': uploadedBy,
      'videoUrl': videoUrl,
    };
  }
}
