import 'package:cloud_firestore/cloud_firestore.dart';

enum ReportStatus { pending, reviewed, approved, rejected }
enum ReportType { offensive, spam, inappropriate, violence, other }

class ContentReport {
  final String id;
  final String contentId; // ID of the post or comment
  final String contentType; // "post" or "comment"
  final String reportedByUserId;
  final String reportedUserId; // User who created the content
  final String reason;
  final ReportType type;
  final ReportStatus status;
  final Timestamp reportedAt;
  final Timestamp? reviewedAt;
  final String? reviewedByUserId;
  final String? reviewNotes;

  ContentReport({
    required this.id,
    required this.contentId,
    required this.contentType,
    required this.reportedByUserId,
    required this.reportedUserId,
    required this.reason,
    required this.type,
    this.status = ReportStatus.pending,
    required this.reportedAt,
    this.reviewedAt,
    this.reviewedByUserId,
    this.reviewNotes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'contentId': contentId,
      'contentType': contentType,
      'reportedByUserId': reportedByUserId,
      'reportedUserId': reportedUserId,
      'reason': reason,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'reportedAt': reportedAt,
      'reviewedAt': reviewedAt,
      'reviewedByUserId': reviewedByUserId,
      'reviewNotes': reviewNotes,
    };
  }

  factory ContentReport.fromMap(Map<String, dynamic> map) {
    return ContentReport(
      id: map['id'] ?? '',
      contentId: map['contentId'] ?? '',
      contentType: map['contentType'] ?? '',
      reportedByUserId: map['reportedByUserId'] ?? '',
      reportedUserId: map['reportedUserId'] ?? '',
      reason: map['reason'] ?? '',
      type: ReportType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => ReportType.other,
      ),
      status: ReportStatus.values.firstWhere(
        (e) => e.toString().split('.').last == map['status'],
        orElse: () => ReportStatus.pending,
      ),
      reportedAt: map['reportedAt'] ?? Timestamp.now(),
      reviewedAt: map['reviewedAt'],
      reviewedByUserId: map['reviewedByUserId'],
      reviewNotes: map['reviewNotes'],
    );
  }
}

class BlockedUser {
  final String id;
  final String blockedByUserId;
  final String blockedUserId;
  final Timestamp blockedAt;
  final String? reason;

  BlockedUser({
    required this.id,
    required this.blockedByUserId,
    required this.blockedUserId,
    required this.blockedAt,
    this.reason,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'blockedByUserId': blockedByUserId,
      'blockedUserId': blockedUserId,
      'blockedAt': blockedAt,
      'reason': reason,
    };
  }

  factory BlockedUser.fromMap(Map<String, dynamic> map) {
    return BlockedUser(
      id: map['id'] ?? '',
      blockedByUserId: map['blockedByUserId'] ?? '',
      blockedUserId: map['blockedUserId'] ?? '',
      blockedAt: map['blockedAt'] ?? Timestamp.now(),
      reason: map['reason'],
    );
  }
} 