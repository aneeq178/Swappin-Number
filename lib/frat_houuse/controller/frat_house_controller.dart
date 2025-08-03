import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as path;
import '../../auth/model/User_model.dart';
import '../models/post_model.dart';
import 'moderation_controller.dart';

class PostsContoller extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  List<UserModel>? users = [];
  final ModerationController _moderationController = Get.put(ModerationController());

  Rxn<UserModel> currentUser = Rxn<UserModel>();

  @override
  void onInit() {
    // uploadFoldersAndFilesToFirestore();
    super.onInit();
    log('in post controller init');
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        fetchCurrentUser(user.uid);
      } else {
        currentUser.value = null;
      }
    });
  }

  Future<void> fetchCurrentUser(String uid) async {
    try {
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
        
        // Ensure following exists in the Firestore data
        if (!userData.containsKey('following')) {
          // If following doesn't exist in Firestore, add it
          await _firestore.collection('users').doc(uid).update({
            'following': []
          });
          userData['following'] = [];
        }
        
        // Create user model from the data
        currentUser.value = UserModel.fromMap(userData);
        
        // Double-check to ensure following is never null
        if (currentUser.value?.following == null) {
          // Log warning
          log('WARNING: following is null after fetchCurrentUser, fixing it');
          // Fix by creating an updated model with an empty following list
          currentUser.value = currentUser.value?.copyWith(following: []);
        }
      }
    } catch (e) {
      log('Failed to fetch user data: $e');
    }
  }

  Future<void> createPost(String content, String avatar, {List<PlatformFile>? mediaFiles}) async {
    log(FirebaseAuth.instance.currentUser!.email.toString());

    if (currentUser.value == null) {
      Get.snackbar('Error', 'No authenticated user.');
      return;
    }
    log(avatar);

    String postId = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();
    
    // Check for offensive content
    bool containsOffensive = _moderationController.containsOffensiveContent(content);
    String filteredContent = content;
    
    // If content contains offensive words, filter it based on user's preference
    if (containsOffensive) {
      // Low filter level - no filtering
      // Medium filter level - mark as potentially offensive
      // High filter level - automatically filter out offensive words
      if (currentUser.value!.contentFilterLevel == 'high') {
        filteredContent = _moderationController.filterOffensiveContent(content);
      }
    }

    // Upload media files if any
    List<MediaAttachment> mediaAttachments = [];
    if (mediaFiles != null && mediaFiles.isNotEmpty) {
      try {
        Get.snackbar('Uploading', 'Uploading media files...',
            snackPosition: SnackPosition.TOP);
        
        for (int i = 0; i < mediaFiles.length; i++) {
          PlatformFile file = mediaFiles[i];
          MediaAttachment? attachment = await _uploadMediaFile(file, postId, i);
          if (attachment != null) {
            mediaAttachments.add(attachment);
          }
        }
      } catch (e) {
        Get.snackbar('Error', 'Failed to upload media: $e',
            snackPosition: SnackPosition.TOP);
        return;
      }
    }

    PostModel post = PostModel(
      id: postId,
      userId: currentUser.value!.id,
      userName: currentUser.value!.name,
      userAvatar: avatar,
      status: containsOffensive && currentUser.value!.contentFilterLevel == 'high' 
          ? PostStatus.pending 
          : PostStatus.pending,
      content: filteredContent,
      createdAt: Timestamp.now(),
      likes: [],
      dislikes: [],
      comments: [],
      containsOffensiveContent: containsOffensive,
      mediaAttachments: mediaAttachments,
    );

    try {
      await _firestore.collection('posts').doc(postId).set(post.toMap());
      Get.back();
      Get.snackbar('Success', 'Post created successfully',
          snackPosition: SnackPosition.TOP);
    } catch (e) {
      Get.snackbar('Error', 'Failed to create post: $e',
          snackPosition: SnackPosition.TOP);
    }
  }

  // Helper method to upload media files to Firebase Storage
  Future<MediaAttachment?> _uploadMediaFile(PlatformFile file, String postId, int index) async {
    try {
      if (file.path == null) {
        log('File path is null for file: ${file.name}');
        return null;
      }

      // Determine media type based on file extension and mime type
      MediaType mediaType = _getMediaType(file);
      
      // Create unique filename
      String fileName = '${postId}_${index}_${file.name}';
      String storagePath = 'posts/$postId/$fileName';
      
      // Upload file to Firebase Storage
      File uploadFile = File(file.path!);
      TaskSnapshot uploadTask = await _storage.ref(storagePath).putFile(uploadFile);
      String downloadUrl = await uploadTask.ref.getDownloadURL();
      
      // Generate thumbnail for videos if needed
      String? thumbnailUrl;
      if (mediaType == MediaType.video) {
        // For now, we'll leave thumbnail generation for later
        // You can implement video thumbnail generation here
        thumbnailUrl = null;
      }
      
      // Create MediaAttachment object
      return MediaAttachment(
        id: '${postId}_$index',
        url: downloadUrl,
        fileName: file.name,
        type: mediaType,
        thumbnailUrl: thumbnailUrl,
        fileSize: file.size,
        mimeType: _getMimeType(file),
      );
    } catch (e) {
      log('Error uploading media file ${file.name}: $e');
      return null;
    }
  }

  // Helper method to determine media type
  MediaType _getMediaType(PlatformFile file) {
    String extension = path.extension(file.name).toLowerCase();
    
    // Image extensions
    if (['.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp'].contains(extension)) {
      return MediaType.image;
    }
    
    // Video extensions
    if (['.mp4', '.mov', '.avi', '.mkv', '.wmv', '.flv', '.webm'].contains(extension)) {
      return MediaType.video;
    }
    
    // Default to document
    return MediaType.document;
  }

  // Helper method to get mime type
  String? _getMimeType(PlatformFile file) {
    String extension = path.extension(file.name).toLowerCase();
    
    switch (extension) {
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.mp4':
        return 'video/mp4';
      case '.mov':
        return 'video/quicktime';
      case '.pdf':
        return 'application/pdf';
      case '.doc':
        return 'application/msword';
      case '.docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      default:
        return null;
    }
  }

  Stream<List<PostModel>> getPostsStream() {
    // Get the current user's ID
    String? currentUserId = _auth.currentUser?.uid;
    
    // Use asyncMap to first fetch blocked users, then filter posts
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap((postsSnapshot) async {
          // Get the current user doc to get blocked users list
          DocumentSnapshot userDoc = await _firestore
              .collection('users')
              .doc(currentUserId)
              .get();
              
          List<String> blockedUsers = [];
          if (userDoc.exists && userDoc.data() != null) {
            Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
            blockedUsers = List<String>.from(userData['blockedUsers'] ?? []);
          }
          
          // Convert snapshot to posts and filter them
          List<PostModel> posts = postsSnapshot.docs
              .map((doc) => PostModel.fromMap(doc.data()))
              .toList();
          
          // Filter out posts from blocked users
          return posts.where((post) => !blockedUsers.contains(post.userId)).toList();
        });
  }

  Future<void> toggleLikeComment(String postId, String commentId) async {
    if (currentUser.value == null) {
      Get.snackbar('Error', 'No authenticated user.');
      return;
    }

    try {
      DocumentReference postRef = _firestore.collection('posts').doc(postId);
      DocumentSnapshot postSnapshot = await postRef.get();

      if (!postSnapshot.exists) {
        Get.snackbar('Error', 'Post does not exist.');
        return;
      }

      PostModel post =
          PostModel.fromMap(postSnapshot.data() as Map<String, dynamic>);
      List<CommentModel> comments = post.comments;

      for (var comment in comments) {
        if (comment.id == commentId) {
          if (comment.likes.contains(currentUser.value!.id)) {
            // Unlike
            comment.likes.remove(currentUser.value!.id);
          } else {
            // Like
            comment.likes.add(currentUser.value!.id);
          }
          break;
        }
      }

      await postRef.update({
        'comments': comments.map((c) => c.toMap()).toList(),
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to toggle like: $e');
    }
  }

  Future<void> toggleLikeReply(
      String postId, String parentCommentId, String replyId) async {
    if (currentUser.value == null) {
      Get.snackbar('Error', 'No authenticated user.');
      return;
    }
    try {
      DocumentReference postRef = _firestore.collection('posts').doc(postId);
      DocumentSnapshot postSnapshot = await postRef.get();

      if (!postSnapshot.exists) {
        Get.snackbar('Error', 'Post does not exist.');
        return;
      }
      PostModel post =
          PostModel.fromMap(postSnapshot.data() as Map<String, dynamic>);
      List<CommentModel> comments = post.comments;

      for (var comment in comments) {
        if (comment.id == parentCommentId) {
          for (var reply in comment.replies) {
            if (reply.id == replyId) {
              if (reply.likes.contains(currentUser.value!.id)) {
                // Unlike
                reply.likes.remove(currentUser.value!.id);
              } else {
                // Like
                reply.likes.add(currentUser.value!.id);
              }
              break;
            }
          }
          break;
        }
      }

      await postRef.update({
        'comments': comments.map((c) => c.toMap()).toList(),
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to toggle like: $e');
    }
  }

  Stream<List<CommentModel>> getCommentsStream(String postId) {
    return _firestore.collection('posts').doc(postId).snapshots().map((doc) {
      if (doc.exists && doc.data() != null) {
        List<dynamic> commentsData = doc.data()!['comments'] ?? [];
        return commentsData
            .map((commentData) => CommentModel.fromMap(commentData))
            .toList();
      }
      return [];
    });
  }

  Future<void> addReply(
      String postId, String parentCommentId, String replyText) async {
    if (currentUser.value == null) {
      Get.snackbar('Error', 'No authenticated user.');
      return;
    }

    String replyId = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();

    CommentModel reply = CommentModel(
      id: replyId,
      userId: currentUser.value!.id,
      userName: currentUser.value!.name,
      userAvatar: currentUser.value!.userAvatar,
      comment: replyText,
      createdAt: Timestamp.now(),
      replies: [],
    );

    try {
      DocumentReference postRef = _firestore.collection('posts').doc(postId);
      DocumentSnapshot postSnapshot = await postRef.get();

      if (!postSnapshot.exists) {
        Get.snackbar('Error', 'Post does not exist.');
        return;
      }

      PostModel post =
          PostModel.fromMap(postSnapshot.data() as Map<String, dynamic>);
      List<CommentModel> comments = post.comments;

      bool commentFound = false;
      for (var comment in comments) {
        if (comment.id == parentCommentId) {
          // Add reply to the specific comment
          comment.replies.add(reply);
          commentFound = true;
          break;
        }
      }

      if (commentFound) {
        await postRef.update({
          'comments': comments.map((c) => c.toMap()).toList(),
        });
        // Get.snackbar('Success', 'Reply added successfully.');
      } else {
        log('Parent comment not found.');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to add reply!! Something went wrong');
      log(e.toString());
    }
  }

  Future<void> toggleLikePost(String postId) async {
    if (currentUser.value == null) {
      Get.snackbar('Error', 'No authenticated user.');
      return;
    }

    try {
      DocumentReference postRef = _firestore.collection('posts').doc(postId);
      DocumentSnapshot postSnapshot = await postRef.get();

      if (!postSnapshot.exists) {
        Get.snackbar('Error', 'Post does not exist.');
        return;
      }

      PostModel post =
          PostModel.fromMap(postSnapshot.data() as Map<String, dynamic>);
      List<String> likes = List.from(post.likes);

      if (likes.contains(currentUser.value!.id)) {
        likes.remove(currentUser.value!.id);
      } else {
        likes.add(currentUser.value!.id);
      }

      await postRef.update({'likes': likes});
    } catch (e) {
      Get.snackbar('Error', 'Failed to toggle like: $e');
    }
  }

  // Like a post
  Future<void> likePost(String postId) async {
    if (currentUser.value == null) {
      Get.snackbar('Error', 'No authenticated user.');
      return;
    }

    try {
      DocumentReference postRef = _firestore.collection('posts').doc(postId);
      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(postRef);
        if (!snapshot.exists) {
          throw Exception("Post does not exist!");
        }

        List<dynamic> likes = snapshot['likes'] ?? [];
        List<dynamic> dislikes = snapshot['dislikes'] ?? [];

        if (likes.contains(currentUser.value!.id)) {
          likes.remove(currentUser.value!.id);
        } else {
          likes.add(currentUser.value!.id);
          dislikes.remove(currentUser.value!.id);
        }

        transaction.update(postRef, {
          'likes': likes,
          'dislikes': dislikes,
        });
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to like post: $e');
    }
  }

  // Dislike a post
  Future<void> dislikePost(String postId) async {
    if (currentUser.value == null) {
      Get.snackbar('Error', 'No authenticated user.');
      return;
    }

    try {
      DocumentReference postRef = _firestore.collection('posts').doc(postId);
      await _firestore.runTransaction((transaction) async {
        DocumentSnapshot snapshot = await transaction.get(postRef);
        if (!snapshot.exists) {
          throw Exception("Post does not exist!");
        }

        List<dynamic> likes = snapshot['likes'] ?? [];
        List<dynamic> dislikes = snapshot['dislikes'] ?? [];

        if (dislikes.contains(currentUser.value!.id)) {
          dislikes.remove(currentUser.value!.id);
        } else {
          dislikes.add(currentUser.value!.id);
          likes.remove(currentUser.value!.id);
        }

        transaction.update(postRef, {
          'likes': likes,
          'dislikes': dislikes,
        });
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to dislike post: $e');
    }
  }

  // Add a comment to a post
  Future<void> addComment(String postId, String comment) async {
    if (currentUser.value == null) {
      Get.snackbar('Error', 'No authenticated user.');
      return;
    }

    try {
      DocumentReference postRef = _firestore.collection('posts').doc(postId);
      DocumentSnapshot postSnapshot = await postRef.get();

      if (!postSnapshot.exists) {
        Get.snackbar('Error', 'Post not found.');
        return;
      }
      
      // Check for offensive content
      bool containsOffensive = _moderationController.containsOffensiveContent(comment);
      String filteredComment = comment;
      
      // Filter comment based on user's preference level
      if (containsOffensive) {
        if (currentUser.value!.contentFilterLevel == 'high') {
          filteredComment = _moderationController.filterOffensiveContent(comment);
        }
      }

      String commentId = DateTime.now().millisecondsSinceEpoch.toString();
      CommentModel newComment = CommentModel(
        id: commentId,
        userId: currentUser.value!.id,
        userName: currentUser.value!.name,
        userAvatar: currentUser.value!.userAvatar,
        comment: filteredComment,
        createdAt: Timestamp.now(),
        containsOffensiveContent: containsOffensive,
        status: containsOffensive && currentUser.value!.contentFilterLevel == 'high'
            ? PostStatus.pending
            : PostStatus.approved,
      );

      PostModel post = PostModel.fromMap(postSnapshot.data() as Map<String, dynamic>);
      List<CommentModel> updatedComments = List.from(post.comments);
      updatedComments.add(newComment);

      await postRef.update({
        'comments': updatedComments.map((c) => c.toMap()).toList(),
      });

      Get.snackbar('Success', 'Comment added.');
    } catch (e) {
      Get.snackbar('Error', 'Failed to add comment: $e');
    }
  }

  Stream<List<String>> getFollowingStream(String currentUserId) {
    return _firestore
        .collection('users')
        .doc(currentUserId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return List<String>.from(snapshot.data()!['following'] ?? []);
      }
      return [];
    });
  }

  Future<void> toggleFollowUser(String targetUserId, bool isFollowing) async {
    if (currentUser.value == null) {
      Get.snackbar('Error', 'No authenticated user.');
      return;
    }

    if (currentUser.value!.id == targetUserId) {
      Get.snackbar('Error', 'You cannot follow/unfollow yourself.');
      return;
    }

    try {
      String action = isFollowing ? 'Unfollowing' : 'Following';
      log('$action user: $targetUserId');

      // Ensure following list is initialized
      if (currentUser.value!.following == null) {
        log('WARNING: following is null in toggleFollowUser, initializing it');
        currentUser.value = currentUser.value!.copyWith(following: []);
      }

      DocumentReference currentUserRef =
          _firestore.collection('users').doc(currentUser.value!.id);
      DocumentReference targetUserRef =
          _firestore.collection('users').doc(targetUserId);
      WriteBatch batch = _firestore.batch();

      if (isFollowing) {
        batch.update(currentUserRef, {
          'following': FieldValue.arrayRemove([targetUserId])
        });
        batch.update(targetUserRef, {
          'followers': FieldValue.arrayRemove([currentUser.value!.id])
        });

        // Update local model (ensure list exists before removing)
        if (currentUser.value!.following != null) {
          currentUser.value!.following.remove(targetUserId);
        }
      } else {
        batch.update(currentUserRef, {
          'following': FieldValue.arrayUnion([targetUserId])
        });
        batch.update(targetUserRef, {
          'followers': FieldValue.arrayUnion([currentUser.value!.id])
        });
        
        // Update local model (ensure list exists before adding)
        if (currentUser.value!.following != null) {
          currentUser.value!.following.add(targetUserId);
        }
      }

      await batch.commit();
      // Update UI after successful operation
      update([targetUserId]);
    } catch (e) {
      String action = isFollowing ? 'unfollow' : 'follow';
      Get.snackbar('Error', 'Failed to $action user: $e');
      log(e.toString());
    }
  }

  // Stream of all users (optional, for displaying users to follow)
  Stream<List<UserModel>>? getUsersStream() {
    // Get current user ID
    String? currentUserId = _auth.currentUser?.uid;
    
    // Use asyncMap to first fetch blocked users, then filter users list
    return _firestore
        .collection('users')
        .snapshots()
        .asyncMap((usersSnapshot) async {
          // Get the current user doc to get blocked users list
          DocumentSnapshot userDoc = await _firestore
              .collection('users')
              .doc(currentUserId)
              .get();
              
          List<String> blockedUsers = [];
          if (userDoc.exists && userDoc.data() != null) {
            Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
            blockedUsers = List<String>.from(userData['blockedUsers'] ?? []);
          }
          
          // Convert snapshot to users and filter them
          List<UserModel> users = usersSnapshot.docs
              .map((doc) => UserModel.fromMap(doc.data()))
              .toList();
          
          // Filter out blocked users
          return users.where((user) => !blockedUsers.contains(user.id)).toList();
        });
  }

  Future<UserModel?> getUserById(String userId) async {
    try {
      log('Fetching user with ID: $userId');
      DocumentSnapshot userSnapshot =
          await _firestore.collection('users').doc(userId).get();
      
      if (userSnapshot.exists && userSnapshot.data() != null) {
        Map<String, dynamic> userData = userSnapshot.data() as Map<String, dynamic>;
        log('Found user: ${userData['name']}');
        return UserModel.fromMap(userData);
      } else {
        log('User document not found or empty for ID: $userId');
        
        // Check if this user has any posts that might contain their info
        QuerySnapshot postSnapshot = await _firestore
            .collection('posts')
            .where('userId', isEqualTo: userId)
            .limit(1)
            .get();
            
        if (postSnapshot.docs.isNotEmpty) {
          Map<String, dynamic> postData = postSnapshot.docs.first.data() as Map<String, dynamic>;
          log('Found user info in post: ${postData['userName']}');
          
          // Create a minimal UserModel from the post data
          return UserModel(
            id: userId,
            name: postData['userName'] ?? 'Unknown User',
            email: '',
            password: '', // Required parameter
            userAvatar: postData['userAvatar'] ?? '',
            phoneNumber: '',
            address: '',
            dateOfBirth: '',
            gender: '',
            phoneCode: '',
            isSubscribed: false,
            isSubscribedWithCourses: false,
            subscriptionId: '',
            following: [],
            followers: [],
            blockedUsers: [],
            booksPurchased: [],
            contentFilterLevel: 'medium',
          );
        }
      }
      
      log('No data found for user ID: $userId');
      return null;
    } catch (e) {
      log('Error fetching user by ID: $e');
      return null;
    }
  }

  Stream<List<Map<String, String>>> getLastTwoLikersInfo(
      List<String> likeUserIds) async* {
    List<Map<String, String>> likersInfo = [];
    int count = 0;

    // Listen to updates in the user IDs and yield the data
    for (int i = likeUserIds.length - 1; i >= 0 && count < 2; i--, count++) {
      String userId = likeUserIds[i];
      UserModel? user = await getUserById(userId); // Assuming this is async
      if (user != null) {
        likersInfo.add({
          'name': user.name,
          'avatar': user.userAvatar,
        });
      }
    }
    yield likersInfo; // Emit the list of likers
  }

  Stream<PostModel> getPostStreamById(String postId) {
    if (postId.isEmpty) {
      throw Exception('Post ID cannot be empty');
    }
    
    String? currentUserId = _auth.currentUser?.uid;
    
    // Stream transformer to check if post is from a blocked user
    return _firestore.collection('posts').doc(postId).snapshots()
      .asyncMap((doc) async {
        if (!doc.exists || doc.data() == null) {
          throw Exception('Post not found');
        }
        
        PostModel post = PostModel.fromMap(doc.data()!);
        
        // Get the current user's blocked users list
        DocumentSnapshot userDoc = await _firestore
            .collection('users')
            .doc(currentUserId)
            .get();
            
        if (userDoc.exists && userDoc.data() != null) {
          Map<String, dynamic> userData = userDoc.data() as Map<String, dynamic>;
          List<String> blockedUsers = List<String>.from(userData['blockedUsers'] ?? []);
          
          // Check if post author is blocked
          if (blockedUsers.contains(post.userId)) {
            throw Exception('This post is from a blocked user');
          }
        }
        
        return post;
      });
  }

  // Get a post by ID (non-stream version for one-time retrieval)
  Future<PostModel?> getPostById(String postId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('posts').doc(postId).get();
      if (doc.exists && doc.data() != null) {
        return PostModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      log('Error fetching post by ID: $e');
      return null;
    }
  }

  // Filter posts to exclude those from blocked users
  Stream<List<PostModel>> getFilteredPostsStream() {
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((query) {
      List<PostModel> allPosts = query.docs
          .map((doc) => PostModel.fromMap(doc.data()))
          .toList();
          
      // Filter out posts from blocked users and posts marked as rejected
      return allPosts.where((post) {
        // Exclude posts from blocked users
        bool isFromBlockedUser = currentUser.value?.blockedUsers.contains(post.userId) ?? false;
        
        // Exclude rejected posts
        bool isRejected = post.status == PostStatus.rejected;
        
        // If user has high content filter, exclude posts with offensive content
        bool filterOffensive = currentUser.value?.contentFilterLevel == 'high' && 
            post.containsOffensiveContent;
            
        return !isFromBlockedUser && !isRejected && !filterOffensive;
      }).toList();
    });
  }
}

class LikedUsers {
  final String name;
  final String avatar;

  LikedUsers({required this.name, required this.avatar});
  Map<String, dynamic> toMap() {
    return {name: '', avatar: ""};
  }
}
