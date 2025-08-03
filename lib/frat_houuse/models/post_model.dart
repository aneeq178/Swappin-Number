// lib/models/post_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

enum PostStatus { pending, approved, rejected, flagged }

enum MediaType { image, video, document }

class MediaAttachment {
  final String id;
  final String url;
  final String fileName;
  final MediaType type;
  final String? thumbnailUrl; // For videos and documents
  final int? fileSize; // in bytes
  final String? mimeType;

  MediaAttachment({
    required this.id,
    required this.url,
    required this.fileName,
    required this.type,
    this.thumbnailUrl,
    this.fileSize,
    this.mimeType,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'url': url,
      'fileName': fileName,
      'type': type.toString().split('.').last,
      'thumbnailUrl': thumbnailUrl,
      'fileSize': fileSize,
      'mimeType': mimeType,
    };
  }

  factory MediaAttachment.fromMap(Map<String, dynamic> map) {
    return MediaAttachment(
      id: map['id'] ?? '',
      url: map['url'] ?? '',
      fileName: map['fileName'] ?? '',
      type: MediaType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => MediaType.document,
      ),
      thumbnailUrl: map['thumbnailUrl'],
      fileSize: map['fileSize'],
      mimeType: map['mimeType'],
    );
  }

  MediaAttachment copyWith({
    String? id,
    String? url,
    String? fileName,
    MediaType? type,
    String? thumbnailUrl,
    int? fileSize,
    String? mimeType,
  }) {
    return MediaAttachment(
      id: id ?? this.id,
      url: url ?? this.url,
      fileName: fileName ?? this.fileName,
      type: type ?? this.type,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      fileSize: fileSize ?? this.fileSize,
      mimeType: mimeType ?? this.mimeType,
    );
  }
}

class PostModel {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String content;
  final Timestamp createdAt;
  final List<String> likes; // List of user IDs who liked
  final List<String> dislikes; // List of user IDs who disliked
  final List<CommentModel> comments;
  final PostStatus status;
  final bool containsOffensiveContent; // Indicates if post contains offensive content
  final int reportCount; // Number of times this post has been reported
  final bool isReviewed; // Whether this post has been reviewed by a moderator
  final Timestamp? reviewedAt; // When this post was last reviewed
  final String? reviewedBy; // ID of user who reviewed this post
  final List<String> reportedBy; // List of users who reported this post
  final List<MediaAttachment> mediaAttachments; // Media files attached to post

  PostModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.content,
    required this.createdAt,
    this.likes = const [],
    this.dislikes = const [],
    this.comments = const [],
    this.status = PostStatus.pending,
    this.containsOffensiveContent = false,
    this.reportCount = 0,
    this.isReviewed = false,
    this.reviewedAt,
    this.reviewedBy,
    this.reportedBy = const [],
    this.mediaAttachments = const [],
  });

  // Convert PostModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'content': content,
      'createdAt': createdAt,
      'likes': likes,
      'dislikes': dislikes,
      'comments': comments.map((c) => c.toMap()).toList(),
      'status': status.toString().split('.').last, // Store as a string
      'containsOffensiveContent': containsOffensiveContent,
      'reportCount': reportCount,
      'isReviewed': isReviewed,
      'reviewedAt': reviewedAt,
      'reviewedBy': reviewedBy,
      'reportedBy': reportedBy,
      'mediaAttachments': mediaAttachments.map((m) => m.toMap()).toList(),
    };
  }

  // Create PostModel from Firestore data
  factory PostModel.fromMap(Map<String, dynamic> map) {
    return PostModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userAvatar: map['userAvatar'] ?? '',
      content: map['content'] ?? '',
      createdAt: map['createdAt'] ?? Timestamp.now(),
      likes: List<String>.from(map['likes'] ?? []),
      dislikes: List<String>.from(map['dislikes'] ?? []),
      comments: map['comments'] != null
          ? List<CommentModel>.from(
              map['comments'].map((c) => CommentModel.fromMap(c)))
          : [],
      status: PostStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => PostStatus.pending,
      ),
      containsOffensiveContent: map['containsOffensiveContent'] ?? false,
      reportCount: map['reportCount'] ?? 0,
      isReviewed: map['isReviewed'] ?? false,
      reviewedAt: map['reviewedAt'],
      reviewedBy: map['reviewedBy'],
      reportedBy: List<String>.from(map['reportedBy'] ?? []),
      mediaAttachments: map['mediaAttachments'] != null
          ? List<MediaAttachment>.from(
              map['mediaAttachments'].map((m) => MediaAttachment.fromMap(m)))
          : [],
    );
  }
  
  // Create a copy with updated fields
  PostModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userAvatar,
    String? content,
    Timestamp? createdAt,
    List<String>? likes,
    List<String>? dislikes,
    List<CommentModel>? comments,
    PostStatus? status,
    bool? containsOffensiveContent,
    int? reportCount,
    bool? isReviewed,
    Timestamp? reviewedAt,
    String? reviewedBy,
    List<String>? reportedBy,
    List<MediaAttachment>? mediaAttachments,
  }) {
    return PostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      dislikes: dislikes ?? this.dislikes,
      comments: comments ?? this.comments,
      status: status ?? this.status,
      containsOffensiveContent: containsOffensiveContent ?? this.containsOffensiveContent,
      reportCount: reportCount ?? this.reportCount,
      isReviewed: isReviewed ?? this.isReviewed,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reportedBy: reportedBy ?? this.reportedBy,
      mediaAttachments: mediaAttachments ?? this.mediaAttachments,
    );
  }
}

class CommentModel {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String comment;
  final Timestamp createdAt;
  final List<CommentModel> replies; // Replies to this comment
  final List<String> likes; // List of user IDs who liked this comment
  final bool containsOffensiveContent; // Indicates if comment contains offensive content
  final int reportCount; // Number of times this comment has been reported
  final bool isReviewed; // Whether this comment has been reviewed by a moderator
  final List<String> reportedBy; // List of users who reported this comment
  final PostStatus status; // Status of comment (can be flagged, pending, etc.)

  CommentModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.comment,
    required this.createdAt,
    this.replies = const [],
    this.likes = const [],
    this.containsOffensiveContent = false,
    this.reportCount = 0,
    this.isReviewed = false,
    this.reportedBy = const [],
    this.status = PostStatus.approved,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'comment': comment,
      'createdAt': createdAt,
      'replies': replies.map((r) => r.toMap()).toList(),
      'likes': likes,
      'containsOffensiveContent': containsOffensiveContent,
      'reportCount': reportCount,
      'isReviewed': isReviewed,
      'reportedBy': reportedBy,
      'status': status.toString().split('.').last,
    };
  }
  
  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userAvatar: map['userAvatar'] ?? '',
      comment: map['comment'] ?? '',
      createdAt: map['createdAt'] ?? Timestamp.now(),
      replies: map['replies'] != null
          ? List<CommentModel>.from(
              map['replies'].map((r) => CommentModel.fromMap(r)))
          : [],
      likes: List<String>.from(map['likes'] ?? []),
      containsOffensiveContent: map['containsOffensiveContent'] ?? false,
      reportCount: map['reportCount'] ?? 0,
      isReviewed: map['isReviewed'] ?? false,
      reportedBy: List<String>.from(map['reportedBy'] ?? []),
      status: map['status'] != null
          ? PostStatus.values.firstWhere(
              (e) => e.toString().split('.').last == map['status'],
              orElse: () => PostStatus.approved,
            )
          : PostStatus.approved,
    );
  }
  
  // Create a copy with updated fields
  CommentModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userAvatar,
    String? comment,
    Timestamp? createdAt,
    List<CommentModel>? replies,
    List<String>? likes,
    bool? containsOffensiveContent,
    int? reportCount,
    bool? isReviewed,
    List<String>? reportedBy,
    PostStatus? status,
  }) {
    return CommentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      replies: replies ?? this.replies,
      likes: likes ?? this.likes,
      containsOffensiveContent: containsOffensiveContent ?? this.containsOffensiveContent,
      reportCount: reportCount ?? this.reportCount,
      isReviewed: isReviewed ?? this.isReviewed,
      reportedBy: reportedBy ?? this.reportedBy,
      status: status ?? this.status,
    );
  }
}
