import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'dart:developer';

enum DisputeStatus { pending, approved, rejected }

class DisputeModel {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String title;
  final String description;
  final String letterContent;
  final Timestamp createdAt;
  final DisputeStatus status;
  final String? adminComment;
  final Timestamp? reviewedAt;
  final String? reviewedBy;
  final String? pdfUrl;
  final Map<String, dynamic>? postGridResponse;
  final String? letterId;
  final String? bureauAddress;

  DisputeModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.title,
    required this.description,
    required this.letterContent,
    required this.createdAt,
    this.status = DisputeStatus.pending,
    this.adminComment,
    this.reviewedAt,
    this.reviewedBy,
    this.pdfUrl,
    this.postGridResponse,
    this.letterId,
    this.bureauAddress,
  });

  // Convert DisputeModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'title': title,
      'description': description,
      'letterContent': letterContent,
      'createdAt': createdAt,
      'status': status.toString().split('.').last,
      'adminComment': adminComment,
      'reviewedAt': reviewedAt,
      'reviewedBy': reviewedBy,
      'pdfUrl': pdfUrl,
      'postGridResponse': postGridResponse != null ? Map<String, dynamic>.from(postGridResponse!) : null,
      'letterId': letterId,
      'bureauAddress': bureauAddress,
    };
  }

  // Create DisputeModel from Firestore data
  factory DisputeModel.fromMap(Map<String, dynamic> map) {
    Map<String, dynamic>? postGridResponse;
    if (map['postGridResponse'] != null) {
      if (map['postGridResponse'] is Map) {
        postGridResponse = Map<String, dynamic>.from(map['postGridResponse']);
      } else if (map['postGridResponse'] is String) {
        // If it's stored as a string, try to parse it as JSON
        try {
          postGridResponse = Map<String, dynamic>.from(
            jsonDecode(map['postGridResponse'] as String)
          );
        } catch (e) {
          log('Error parsing postGridResponse: $e');
          postGridResponse = null;
        }
      }
    }

    return DisputeModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      userAvatar: map['userAvatar'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      letterContent: map['letterContent'] ?? '',
      createdAt: map['createdAt'] ?? Timestamp.now(),
      status: map['status'] != null
          ? DisputeStatus.values.firstWhere(
              (e) => e.toString().split('.').last == map['status'],
              orElse: () => DisputeStatus.pending,
            )
          : DisputeStatus.pending,
      adminComment: map['adminComment'],
      reviewedAt: map['reviewedAt'],
      reviewedBy: map['reviewedBy'],
      pdfUrl: map['pdfUrl'],
      postGridResponse: postGridResponse,
      letterId: map['letterId'],
      bureauAddress: map['bureauAddress'],
    );
  }

  // Create a copy with updated fields
  DisputeModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userAvatar,
    String? title,
    String? description,
    String? letterContent,
    Timestamp? createdAt,
    DisputeStatus? status,
    String? adminComment,
    Timestamp? reviewedAt,
    String? reviewedBy,
    String? pdfUrl,
    Map<String, dynamic>? postGridResponse,
    String? letterId,
    String? bureauAddress,
  }) {
    return DisputeModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatar: userAvatar ?? this.userAvatar,
      title: title ?? this.title,
      description: description ?? this.description,
      letterContent: letterContent ?? this.letterContent,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      adminComment: adminComment ?? this.adminComment,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      pdfUrl: pdfUrl ?? this.pdfUrl,
      postGridResponse: postGridResponse ?? this.postGridResponse,
      letterId: letterId ?? this.letterId,
      bureauAddress: bureauAddress ?? this.bureauAddress,
    );
  }
} 