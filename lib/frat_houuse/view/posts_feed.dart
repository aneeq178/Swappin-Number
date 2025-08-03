import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auth/model/User_model.dart';

import '../../common/custom_loading_indicator.dart';
import '../../constants/colors.dart';
import '../controller/frat_house_controller.dart';
import '../models/post_model.dart';
import 'create_post.dart';
import 'post_details.dart';
import '../controller/moderation_controller.dart';
import 'report_dialog.dart';

class PostsFeed extends StatefulWidget {
  final isAutomaticallyImplyLeading;
  const PostsFeed({super.key, this.isAutomaticallyImplyLeading = false});

  @override
  State<PostsFeed> createState() => _PostsFeedState();
}

class _PostsFeedState extends State<PostsFeed> {
  final PostsContoller postsController = Get.find<PostsContoller>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        automaticallyImplyLeading: widget.isAutomaticallyImplyLeading,
        title: Text('The Frat House',
            style: TextStyle(
              color: AppColors.primaryButtonColor,
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
            )),
        actions: [
          // Add Post Button
          Container(
            height: 40.h,
            margin: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: const BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: () {
                Get.to(() => const CreatePost());
              },
              icon: const Icon(Icons.add),
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<PostModel>>(
        stream: postsController.getPostsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Error loading posts'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
                child: CustomLoadingIndicator(
              size: 25.w,
            ));
          }

          if (snapshot.data == null || snapshot.data!.isEmpty) {
            return const Center(child: Text('No posts available'));
          }

          List<PostModel> posts = snapshot.data!;
          List<UserModel> users0 = [];

          log('Posts loaded: ${posts.length}');

          return SingleChildScrollView(
            child: Column(
              children: [
                // Stream for users near you
                StreamBuilder<List<UserModel>>(
                  stream: postsController.getUsersStream(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(child: Text('Error loading users'));
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SizedBox();
                    }
                    if (snapshot.data!.isEmpty) {
                      return const SizedBox();
                    }

                    users0 = snapshot.data!;

                    log('Users data: ${users0.length} users found');
                    // Debug each user object
                    for (int i = 0; i < users0.length; i++) {
                      final avatar = users0[i].userAvatar;
                      final shortAvatar = avatar != null && avatar.length > 30
                          ? '${avatar.substring(0, 30)}...'
                          : avatar;
                      log('User $i - id: ${users0[i].id}, name: ${users0[i].name}, avatar: $shortAvatar');
                    }

                    // Check if most users have empty strings for required fields
                    final hasEmptyIds =
                        users0.where((u) => u.id.isEmpty).isNotEmpty;
                    if (hasEmptyIds) {
                      log('WARNING: Some users have empty IDs!');
                      // Filter out users with empty IDs
                      users0 = users0.where((u) => u.id.isNotEmpty).toList();
                    }

                    if (users0.isEmpty) {
                      return const SizedBox();
                    }

                    final currentUserId =
                        FirebaseAuth.instance.currentUser?.uid;
                    final bool currentUserExists = currentUserId != null;
                    if (!currentUserExists) {
                      log('WARNING: Current user is null!');
                    }

                    // Filter out the current user for display
                    final displayUsers = currentUserId != null
                        ? users0.where((u) => u.id != currentUserId).toList()
                        : users0;

                    // Debug the display users in more detail
                    log('DISPLAY: Found ${displayUsers.length} users to display (excluding current user)');

                    if (displayUsers.isEmpty) {
                      log('WARNING: No users to display after filtering!');
                      return const SizedBox();
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title with count
                        Padding(
                          padding: EdgeInsets.all(20.0.w),
                          child: Text(
                            "Members Near You | ${displayUsers.length}",
                            style: TextStyle(
                                fontSize: 20.sp, fontWeight: FontWeight.bold),
                          ),
                        ),

                        // Users list - simpler implementation
                        Container(
                          height: 170.h,
                          width: double.infinity,
                          color: Colors.grey[50],
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: displayUsers.length,
                            padding: EdgeInsets.symmetric(horizontal: 15.w),
                            itemBuilder: (context, index) {
                              final user = displayUsers[index];

                              // Skip empty IDs - safety check
                              if (user.id.isEmpty) {
                                return const SizedBox.shrink();
                              }

                              // Log each user we're trying to render
                              log('Rendering user at index $index: ${user.name}');

                              // Simplified user card
                              return _UserCard(user: user);
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),

                SizedBox(
                  height: 0.55.sh,
                  child: posts.isEmpty
                      ? const Center(child: Text('No approved posts yet'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: posts.length,
                          itemBuilder: (context, index) {
                            if (index >= posts.length) {
                              return const SizedBox.shrink();
                            }

                            PostModel post = posts[index];
                            if (post == null) {
                              return const SizedBox.shrink();
                            }

                            return post.status == PostStatus.approved
                                ? ActivityPost(
                                    post: post,
                                    users: users0,
                                  )
                                : const SizedBox.shrink();
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ActivityPost extends StatefulWidget {
  final PostModel post;
  final List<UserModel> users;

  const ActivityPost({super.key, required this.post, required this.users});

  @override
  State<ActivityPost> createState() => _ActivityPostState();
}

class _ActivityPostState extends State<ActivityPost> {
  final PostsContoller postsController = Get.find<PostsContoller>();

  @override
  Widget build(BuildContext context) {
    // Validate post ID first
    if (widget.post.id.isEmpty) {
      log('ERROR: Empty post ID detected');
      return const SizedBox.shrink();
    }

    // Check if the current user has liked or disliked the post
    final currentUserId = postsController.currentUser.value?.id;
    bool isLiked =
        currentUserId != null && widget.post.likes.contains(currentUserId);
    bool isDisliked =
        currentUserId != null && widget.post.dislikes.contains(currentUserId);

    return GestureDetector(
      onTap: () {
        if (widget.post.id.isNotEmpty) {
          Get.to(() => PostDetails(postId: widget.post.id));
        }
      },
      child: RepaintBoundary(
        // Prevent unnecessary repaints for each card
        child: Card(
          color: Colors.white,
          elevation: 2,
          margin: EdgeInsets.symmetric(vertical: 8.0.h),
          child: Padding(
            padding: EdgeInsets.all(12.0.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Post Header with Follow Button
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      backgroundImage: widget.post.userAvatar != null
                          ? CachedNetworkImageProvider(
                              widget.post.userAvatar,
                              // Adding the cacheKey ensures it won't reload unnecessarily
                              cacheKey: widget.post.userAvatar,
                            )
                          : null,
                      backgroundColor:
                          widget.post.userAvatar == null ? Colors.grey : null,
                      child: widget.post.userAvatar == null
                          ? const Icon(Icons.person, color: Colors.white)
                          : null,
                      radius: 25.w,
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (FirebaseAuth.instance.currentUser?.uid != null &&
                                    FirebaseAuth.instance.currentUser!.uid !=
                                        widget.post.userId)
                                ? widget.post.userName ?? "Unknown User"
                                : 'You',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16.sp),
                          ),
                          const Text(
                            "in general",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    // Add popup menu for post options
                    if (FirebaseAuth.instance.currentUser?.uid != null &&
                        FirebaseAuth.instance.currentUser!.uid !=
                            widget.post.userId)
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'report') {
                            showDialog(
                              context: context,
                              builder: (context) => ReportDialog(
                                contentId: widget.post.id,
                                contentType: 'post',
                                reportedUserId: widget.post.userId,
                              ),
                            );
                          } else if (value == 'block') {
                            // Handle block user
                            Get.find<ModerationController>()
                                .blockUser(widget.post.userId);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem<String>(
                            value: 'report',
                            child: Row(
                              children: [
                                Icon(Icons.flag, color: Colors.orange),
                                SizedBox(width: 8),
                                Text('Report Post'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'block',
                            child: Row(
                              children: [
                                Icon(Icons.block, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Block User'),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                SizedBox(height: 16.h),
                // Post Content
                Text(
                  widget.post.content,
                  style: TextStyle(fontSize: 14.sp),
                ),
                SizedBox(height: 16.h),
                
                // Media Attachments
                if (widget.post.mediaAttachments.isNotEmpty) ...[
                  _buildMediaAttachments(widget.post.mediaAttachments),
                  SizedBox(height: 16.h),
                ],
                // Likes, Dislikes, and Comments Overview
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: StreamBuilder<PostModel>(
                          stream:
                              postsController.getPostStreamById(widget.post.id),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(child: SizedBox());
                            }

                            if (snapshot.hasError) {
                              return Center(
                                  child: Text('Error: ${snapshot.error}'));
                            }

                            if (!snapshot.hasData) {
                              return const Center(
                                  child: Text('No post data found.'));
                            }

                            final post = snapshot.data!;
                            List<String> likeUserIds = post.likes;

                            return StreamBuilder<List<Map<String, String>>>(
                              stream: postsController
                                  .getLastTwoLikersInfo(likeUserIds),
                              builder: (context, snapshot) {
                                if (snapshot.hasError) {
                                  return Text(
                                    'Error loading likes',
                                    style: TextStyle(
                                        fontSize: 12.sp, color: Colors.red),
                                  );
                                }
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Text(
                                    "Liked by",
                                    style: TextStyle(
                                        fontSize: 12.sp, color: Colors.grey),
                                  ); // Show loading spinner while fetching
                                }
                                if (!snapshot.hasData ||
                                    snapshot.data!.isEmpty) {
                                  return Text(
                                    "",
                                    style: TextStyle(
                                        fontSize: 12.sp, color: Colors.grey),
                                  );
                                }
                                List<Map<String, String>> likersInfo =
                                    snapshot.data!;

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    likersInfo.isNotEmpty
                                        ? Row(
                                            children: [
                                              // Stacked profile images
                                              SizedBox(
                                                height: 24.h,
                                                width: (likersInfo.length > 1
                                                    ? (20.w +
                                                        (likersInfo.length -
                                                                1) *
                                                            14.w)
                                                    : 20.w),
                                                child: Stack(
                                                  children: List.generate(
                                                    likersInfo.length > 3
                                                        ? 3
                                                        : likersInfo.length,
                                                    (index) {
                                                      return Positioned(
                                                        left: index * 14.w,
                                                        child: Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            shape:
                                                                BoxShape.circle,
                                                            border: Border.all(
                                                              color: Theme.of(
                                                                      context)
                                                                  .scaffoldBackgroundColor,
                                                              width: 2.w,
                                                            ),
                                                          ),
                                                          child: CircleAvatar(
                                                            backgroundImage: CachedNetworkImageProvider(
                                                                likersInfo[
                                                                        index]
                                                                    ['avatar']!,
                                                                cacheKey: likersInfo[
                                                                        index][
                                                                    'avatar']!),
                                                            radius: 10.w,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 8.w),
                                              // Like text with names
                                              Flexible(
                                                child: Text.rich(
                                                  TextSpan(
                                                    children: [
                                                      TextSpan(
                                                        text: 'Liked by ',
                                                        style: TextStyle(
                                                          fontSize: 12.sp,
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                      TextSpan(
                                                        text: likersInfo
                                                            .first['name']!,
                                                        style: TextStyle(
                                                          fontSize: 12.sp,
                                                          color:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .bodyMedium
                                                                  ?.color,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      if (likersInfo.length >
                                                          1) ...[
                                                        TextSpan(
                                                          text: ' and ',
                                                          style: TextStyle(
                                                            fontSize: 12.sp,
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                        TextSpan(
                                                          text:
                                                              '${likersInfo.length - 1} other${likersInfo.length - 1 == 1 ? '' : 's'}',
                                                          style: TextStyle(
                                                            fontSize: 12.sp,
                                                            color: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .bodyMedium
                                                                ?.color,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        : const SizedBox(),
                                  ],
                                );
                              },
                            );
                          }),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                // Like, Dislike, and Comment Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (widget.post.id.isNotEmpty) {
                              postsController.likePost(widget.post.id);
                            }
                          },
                          child: Image.asset(
                            './assets/images/like.png',
                            width: 16.w,
                            height: 16.h,
                            color: isLiked ? Colors.blue : Colors.black,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        GestureDetector(
                          onTap: () {
                            if (widget.post.id.isNotEmpty) {
                              postsController.dislikePost(widget.post.id);
                            }
                          },
                          child: Image.asset(
                            './assets/images/dislike.png',
                            width: 16.w,
                            height: 16.h,
                            color: isDisliked ? Colors.red : Colors.black,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (widget.post.id.isNotEmpty) {
                              Get.to(() => PostDetails(postId: widget.post.id));
                            }
                          },
                          child: Image.asset(
                            './assets/images/comment.png',
                            width: 16.w,
                            height: 16.h,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Text(
                          widget.post.comments.length.toString(),
                          style: TextStyle(fontSize: 10.sp),
                        )
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Method to build media attachments display
  Widget _buildMediaAttachments(List<MediaAttachment> attachments) {
    if (attachments.isEmpty) return const SizedBox();
    
    return Container(
      constraints: BoxConstraints(maxHeight: 300.h),
      child: attachments.length == 1 
          ? _buildSingleMediaAttachment(attachments.first)
          : _buildMultipleMediaAttachments(attachments),
    );
  }

  Widget _buildSingleMediaAttachment(MediaAttachment attachment) {
    switch (attachment.type) {
      case MediaType.image:
        return ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: CachedNetworkImage(
            imageUrl: attachment.url,
            width: double.infinity,
            height: 200.h,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              width: double.infinity,
              height: 200.h,
              color: Colors.grey[300],
              child: Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              width: double.infinity,
              height: 200.h,
              color: Colors.grey[300],
              child: Icon(Icons.error),
            ),
          ),
        );
      case MediaType.video:
        return Container(
          width: double.infinity,
          height: 200.h,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (attachment.thumbnailUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: CachedNetworkImage(
                    imageUrl: attachment.thumbnailUrl!,
                    width: double.infinity,
                    height: 200.h,
                    fit: BoxFit.cover,
                  ),
                ),
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(30.r),
                ),
                child: Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 40.sp,
                ),
              ),
              Positioned(
                bottom: 8.h,
                right: 8.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.videocam, color: Colors.white, size: 12.sp),
                      SizedBox(width: 4.w),
                      Text(
                        'Video',
                        style: TextStyle(color: Colors.white, fontSize: 10.sp),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      case MediaType.document:
        return Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              Icon(
                Icons.description,
                color: AppColors.primaryButtonColor,
                size: 40.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.fileName,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (attachment.fileSize != null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        _formatFileSize(attachment.fileSize!),
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.download,
                color: AppColors.primaryButtonColor,
                size: 20.sp,
              ),
            ],
          ),
        );
    }
  }

  Widget _buildMultipleMediaAttachments(List<MediaAttachment> attachments) {
    return SizedBox(
      height: 150.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: attachments.length,
        itemBuilder: (context, index) {
          MediaAttachment attachment = attachments[index];
          return Container(
            width: 120.w,
            margin: EdgeInsets.only(right: 8.w),
            child: _buildMiniMediaAttachment(attachment),
          );
        },
      ),
    );
  }

  Widget _buildMiniMediaAttachment(MediaAttachment attachment) {
    switch (attachment.type) {
      case MediaType.image:
        return ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: CachedNetworkImage(
            imageUrl: attachment.url,
            width: 120.w,
            height: 150.h,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey[300],
              child: Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[300],
              child: Icon(Icons.error),
            ),
          ),
        );
      case MediaType.video:
        return Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (attachment.thumbnailUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.r),
                  child: CachedNetworkImage(
                    imageUrl: attachment.thumbnailUrl!,
                    width: 120.w,
                    height: 150.h,
                    fit: BoxFit.cover,
                  ),
                ),
              Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 30.sp,
              ),
            ],
          ),
        );
      case MediaType.document:
        return Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.description,
                color: AppColors.primaryButtonColor,
                size: 30.sp,
              ),
              SizedBox(height: 8.h),
              Text(
                attachment.fileName,
                style: TextStyle(fontSize: 10.sp),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}

class _UserCard extends StatefulWidget {
  final UserModel user;

  const _UserCard({super.key, required this.user});

  @override
  State<_UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<_UserCard> {
  final PostsContoller postsController = Get.find<PostsContoller>();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      margin: EdgeInsets.symmetric(horizontal: 5.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
            child: CircleAvatar(
              backgroundImage: widget.user.userAvatar != null &&
                      widget.user.userAvatar.isNotEmpty
                  ? CachedNetworkImageProvider(widget.user.userAvatar)
                  : null,
              backgroundColor: widget.user.userAvatar == null ||
                      widget.user.userAvatar.isEmpty
                  ? Colors.grey
                  : null,
              child: widget.user.userAvatar == null ||
                      widget.user.userAvatar.isEmpty
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
              radius: 35.w,
            ),
          ),

          // Name
          Text(
            widget.user.name ?? "Unknown",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
          ),

          // Follow button
          ElevatedButton(
            onPressed: () {
              try {
                // Check if postsController can be found
                if (!Get.isRegistered<PostsContoller>()) {
                  log('ERROR: PostsController is not registered');
                  return;
                }

                final postsController = Get.find<PostsContoller>();
                log('DEBUG: Found controller: ${postsController.hashCode}');

                // Debug the state of currentUser.value
                if (postsController.currentUser.value == null) {
                  log('DEBUG: currentUser.value is null');
                  return;
                }

                log('DEBUG: currentUser ID: ${postsController.currentUser.value!.id}');

                // Safety check for following
                if (postsController.currentUser.value!.following == null) {
                  log('DEBUG: following is null, initializing it');
                  // This is safe because we checked currentUser.value is not null
                  postsController.currentUser.value = postsController
                      .currentUser.value!
                      .copyWith(following: []);
                }

                final List<String> following =
                    postsController.currentUser.value!.following;
                final bool isFollowing = following.contains(widget.user.id);

                log('DEBUG: About to toggleFollow. User: ${widget.user.id}, isFollowing: $isFollowing');

                // Call toggleFollowUser after all null checks pass
                postsController.toggleFollowUser(widget.user.id, isFollowing);

                // Force UI refresh (since we're not using GetBuilder anymore)
                setState(() {});
              } catch (e) {
                log('ERROR in follow button: $e');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              minimumSize: Size(80.w, 30.h),
            ),
            child: Builder(
              builder: (context) {
                // Use a regular Builder instead of GetBuilder
                try {
                  if (!Get.isRegistered<PostsContoller>()) {
                    log('ERROR: PostsController is not registered in Builder');
                    return const Text(
                      'Follow',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                      ),
                    );
                  }

                  final controller = Get.find<PostsContoller>();
                  // Check if controller or user has been initialized properly
                  if (controller.currentUser.value == null) {
                    log('WARNING: controller.currentUser.value is null in Builder for user ${widget.user.id}');
                    return const Text(
                      'Follow',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                      ),
                    );
                  }

                  // Safely access following with multiple checks
                  if (controller.currentUser.value!.following == null) {
                    log('WARNING: following is null in Builder for user ${widget.user.id}');
                    return const Text(
                      'Follow',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                      ),
                    );
                  }

                  final following = controller.currentUser.value!.following;
                  bool isFollowing = following.contains(widget.user.id);
                  return Text(
                    isFollowing ? 'Following' : 'Follow',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 12.sp,
                    ),
                  );
                } catch (e) {
                  log('ERROR in Builder: $e');
                  return const Text(
                    'Follow',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 12,
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
