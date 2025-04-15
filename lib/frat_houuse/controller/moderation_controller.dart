import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import '../../auth/model/User_model.dart';
import '../models/moderation_model.dart';
import '../models/post_model.dart';

class ModerationController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Observable variables
  var isLoading = false.obs;
  var currentUser = Rxn<UserModel>();
  var blockedUsers = <BlockedUser>[].obs;
  var reportedContent = <ContentReport>[].obs;
  
  // List of offensive words to filter
  final List<String> offensiveWords = [
    'offensive', 'hate', 'racial', 'slur', 'explicit',
    // Add more offensive words here
  ];
  
  @override
  void onInit() {
    super.onInit();
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        fetchCurrentUser(user.uid);
        fetchBlockedUsers(user.uid);
      } else {
        currentUser.value = null;
        blockedUsers.clear();
      }
    });
  }
  
  Future<void> fetchCurrentUser(String uid) async {
    try {
      isLoading.value = true;
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        currentUser.value = UserModel.fromMap(userDoc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      log('Failed to fetch user data: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Fetch users blocked by the current user
  Future<void> fetchBlockedUsers(String userId) async {
    try {
      isLoading.value = true;
      QuerySnapshot snapshot = await _firestore
          .collection('blocked_users')
          .where('blockedByUserId', isEqualTo: userId)
          .get();
      
      blockedUsers.value = snapshot.docs
          .map((doc) => BlockedUser.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log('Error fetching blocked users: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Block a user
  Future<void> blockUser(String targetUserId, {String? reason}) async {
    try {
      if (currentUser.value == null) {
        Get.snackbar('Error', 'No authenticated user.');
        return;
      }
      
      isLoading.value = true;
      String blockId = "${currentUser.value!.id}_$targetUserId";
      
      // Create a BlockedUser document
      BlockedUser blockedUser = BlockedUser(
        id: blockId,
        blockedByUserId: currentUser.value!.id,
        blockedUserId: targetUserId,
        blockedAt: Timestamp.now(),
        reason: reason,
      );
      
      // Add to Firebase
      await _firestore.collection('blocked_users').doc(blockId).set(blockedUser.toMap());
      
      // Update current user's blockedUsers array
      await _firestore.collection('users').doc(currentUser.value!.id).update({
        'blockedUsers': FieldValue.arrayUnion([targetUserId])
      });
      
      // Update local state
      List<String> updatedBlockedUsers = List.from(currentUser.value!.blockedUsers);
      updatedBlockedUsers.add(targetUserId);
      currentUser.value = currentUser.value!.copyWith(blockedUsers: updatedBlockedUsers);
      
      // Fetch updated list of blocked users
      await fetchBlockedUsers(currentUser.value!.id);
      
      Get.snackbar('Success', 'User has been blocked.');
    } catch (e) {
      Get.snackbar('Error', 'Failed to block user: $e');
      log('Error blocking user: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Unblock a user
  Future<void> unblockUser(String targetUserId) async {
    try {
      if (currentUser.value == null) {
        Get.snackbar('Error', 'No authenticated user.');
        return;
      }
      
      isLoading.value = true;
      String blockId = "${currentUser.value!.id}_$targetUserId";
      
      // Remove from Firebase
      await _firestore.collection('blocked_users').doc(blockId).delete();
      
      // Update current user's blockedUsers array
      await _firestore.collection('users').doc(currentUser.value!.id).update({
        'blockedUsers': FieldValue.arrayRemove([targetUserId])
      });
      
      // Update local state
      List<String> updatedBlockedUsers = List.from(currentUser.value!.blockedUsers);
      updatedBlockedUsers.remove(targetUserId);
      currentUser.value = currentUser.value!.copyWith(blockedUsers: updatedBlockedUsers);
      
      // Fetch updated list of blocked users
      await fetchBlockedUsers(currentUser.value!.id);
      
      Get.snackbar('Success', 'User has been unblocked.');
    } catch (e) {
      Get.snackbar('Error', 'Failed to unblock user: $e');
      log('Error unblocking user: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Check if a user is blocked
  bool isUserBlocked(String userId) {
    return currentUser.value?.blockedUsers.contains(userId) ?? false;
  }
  
  // Report content (post or comment)
  Future<void> reportContent({
    required String contentId,
    required String contentType, // "post" or "comment"
    required String reportedUserId,
    required String reason,
    required ReportType type,
  }) async {
    try {
      if (currentUser.value == null) {
        Get.snackbar('Error', 'No authenticated user.');
        return;
      }
      
      isLoading.value = true;
      String reportId = DateTime.now().millisecondsSinceEpoch.toString();
      
      // Check if content exists
      DocumentSnapshot contentSnapshot = await _firestore
          .collection(contentType == 'post' ? 'posts' : 'comments')
          .doc(contentId)
          .get();
      
      if (!contentSnapshot.exists) {
        Get.snackbar('Error', 'The content you are trying to report no longer exists.');
        return;
      }
      
      // Check if already reported
      QuerySnapshot existingReports = await _firestore
          .collection('content_reports')
          .where('contentId', isEqualTo: contentId)
          .where('reportedByUserId', isEqualTo: currentUser.value!.id)
          .get();
      
      if (existingReports.docs.isNotEmpty) {
        Get.snackbar('Already Reported', 'You have already reported this content.');
        return;
      }
      
      // Create report
      ContentReport report = ContentReport(
        id: reportId,
        contentId: contentId,
        contentType: contentType,
        reportedByUserId: currentUser.value!.id,
        reportedUserId: reportedUserId,
        reason: reason,
        type: type,
        reportedAt: Timestamp.now(),
      );
      
      // Save report
      await _firestore.collection('content_reports').doc(reportId).set(report.toMap());
      
      // Update reportCount and reportedBy fields in the content document
      await _firestore
          .collection(contentType == 'post' ? 'posts' : 'comments')
          .doc(contentId)
          .update({
            'reportCount': FieldValue.increment(1),
            'reportedBy': FieldValue.arrayUnion([currentUser.value!.id]),
            'status': contentType == 'post' 
                ? PostStatus.flagged.toString().split('.').last
                : PostStatus.flagged.toString().split('.').last,
          });
      
      Get.snackbar(
        'Content Reported', 
        'Thank you for reporting this content. We will review it within 24 hours.'
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to report content: $e');
      log('Error reporting content: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  // Check text for offensive content
  bool containsOffensiveContent(String text) {
    String lowerText = text.toLowerCase();
    for (String word in offensiveWords) {
      if (lowerText.contains(word)) {
        return true;
      }
    }
    return false;
  }
  
  // Filter offensive content from a string
  String filterOffensiveContent(String text) {
    String filteredText = text;
    for (String word in offensiveWords) {
      String replacement = '*' * word.length;
      filteredText = filteredText.replaceAll(
        RegExp(word, caseSensitive: false), 
        replacement
      );
    }
    return filteredText;
  }
  
  // Get user details by user ID
  Future<Map<String, dynamic>?> getUserDetails(String userId) async {
    try {
      log('Fetching user details for userId: $userId');
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(userId).get();
      
      if (userDoc.exists && userDoc.data() != null) {
        Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
        log('User data found: ${userData['name']}');
        return userData;
      } else {
        log('User document does not exist or is empty for userId: $userId');
        
        // As a fallback, try to find the user in the blocked_users collection
        QuerySnapshot blockedUserDocs = await _firestore
            .collection('blocked_users')
            .where('blockedUserId', isEqualTo: userId)
            .limit(1)
            .get();
        
        if (blockedUserDocs.docs.isNotEmpty) {
          String blockId = blockedUserDocs.docs.first.id;
          log('Found user in blocked_users with block ID: $blockId');
          
          // Get the name from the documents that reference this user
          // This is just a fallback measure if the user document doesn't exist
          return {
            'name': 'Blocked User ($userId)',
            'userAvatar': '',
          };
        }
      }
      
      log('Could not find any data for userId: $userId');
      return {
        'name': 'Unknown User',
        'userAvatar': '',
      };
    } catch (e) {
      log('Error fetching user details: $e');
      return {
        'name': 'Error Loading User',
        'userAvatar': '',
      };
    }
  }
  
  // Admin function: Get all pending reports
  Future<List<ContentReport>> getPendingReports() async {
    try {
      isLoading.value = true;
      QuerySnapshot snapshot = await _firestore
          .collection('content_reports')
          .where('status', isEqualTo: ReportStatus.pending.toString().split('.').last)
          .orderBy('reportedAt', descending: true)
          .get();
          
      return snapshot.docs
          .map((doc) => ContentReport.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log('Error fetching pending reports: $e');
      return [];
    } finally {
      isLoading.value = false;
    }
  }
  
  // Admin function: Update report status
  Future<void> updateReportStatus(String reportId, ReportStatus status, String? notes) async {
    try {
      isLoading.value = true;
      
      await _firestore.collection('content_reports').doc(reportId).update({
        'status': status.toString().split('.').last,
        'reviewedAt': Timestamp.now(),
        'reviewedByUserId': _auth.currentUser!.uid,
        'reviewNotes': notes,
      });
      
      // Get report
      DocumentSnapshot reportDoc = await _firestore
          .collection('content_reports')
          .doc(reportId)
          .get();
          
      if (reportDoc.exists) {
        ContentReport report = ContentReport.fromMap(reportDoc.data() as Map<String, dynamic>);
        
        // Update the referenced content (post or comment)
        PostStatus contentStatus = status == ReportStatus.approved 
            ? PostStatus.rejected 
            : PostStatus.approved;
            
        await _firestore
            .collection(report.contentType == 'post' ? 'posts' : 'comments')
            .doc(report.contentId)
            .update({
              'status': contentStatus.toString().split('.').last,
              'isReviewed': true,
              'reviewedAt': Timestamp.now(),
              'reviewedBy': _auth.currentUser!.uid,
            });
            
        // If report is approved (i.e., the content violated guidelines), potentially take action against user
        if (status == ReportStatus.approved) {
          // TODO: Implement user warning or banning logic
        }
      }
      
    } catch (e) {
      log('Error updating report status: $e');
    } finally {
      isLoading.value = false;
    }
  }
} 