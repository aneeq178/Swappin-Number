import 'dart:developer';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/frat_houuse/controller/frat_house_controller.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/post_model.dart';
import '../controller/moderation_controller.dart';
import 'report_dialog.dart';

class PostDetails extends StatelessWidget {
  final String postId;

  const PostDetails({super.key, required this.postId});

  @override
  Widget build(BuildContext context) {
    final PostsContoller firebaseController = Get.find<PostsContoller>();
    final ModerationController moderationController =
        Get.find<ModerationController>();
    final TextEditingController commentController = TextEditingController();
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon:
              Icon(Icons.arrow_back, color: theme.iconTheme.color, size: 24.sp),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.report_problem_outlined,
                color: theme.colorScheme.error, size: 24.sp),
            onPressed: () async {
              // Get the post first to get userId
              PostModel? post = await firebaseController.getPostById(postId);
              if (post == null) {
                Get.snackbar('Error', 'Post not found');
                return;
              }
              // Show report dialog
              showDialog(
                context: context,
                builder: (context) => ReportDialog(
                  contentId: postId,
                  contentType: 'post',
                  reportedUserId: post.userId,
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.notifications,
                color: theme.colorScheme.error, size: 24.sp),
            onPressed: () {
              // Handle notification action
            },
          ),
        ],
      ),
      body: StreamBuilder<PostModel>(
        stream: firebaseController.getPostStreamById(postId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CustomLoadingIndicator(
              size: 25,
            ));
          }

          if (snapshot.hasError) {
            // Check if error is because post is from a blocked user
            if (snapshot.error.toString().contains('blocked user')) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.block,
                        size: 48.sp, color: theme.colorScheme.error),
                    SizedBox(height: 16.h),
                    Text(
                      'This post is from a blocked user',
                      style: TextStyle(fontSize: 18.sp),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'You won\'t see content from blocked users',
                      style: TextStyle(
                          fontSize: 14.sp,
                          color: theme.textTheme.bodyMedium?.color),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 24.h),
                    ElevatedButton(
                      onPressed: () => Get.back(),
                      child: const Text('Go Back'),
                    ),
                    SizedBox(height: 16.h),
                    TextButton(
                      onPressed: () => Get.toNamed('/blocked-users'),
                      child: const Text('Manage Blocked Users'),
                    ),
                  ],
                ),
              );
            }
            // For other errors
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No post data found.'));
          }

          final post = snapshot.data!;
          List<String> likeUserIds = post.likes;
          log(post.likes.toString());
          log(post.userAvatar.toString());

          // Fetch last two likers' names
          return StreamBuilder<List<Map<String, String>>>(
            stream: firebaseController.getLastTwoLikersInfo(likeUserIds),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CustomLoadingIndicator(size: 25);
              }
              List<Map<String, String>> likersInfo = snapshot.data!;

              return SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10.h),

                      Row(
                        children: [
                          CircleAvatar(
                            backgroundImage: NetworkImage(post.userAvatar),
                            radius: 25.r,
                          ),
                          SizedBox(width: 10.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    post.userName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                  SizedBox(width: 5.w),
                                  Icon(Icons.verified,
                                      color: Colors.blue, size: 16.sp),
                                ],
                              ),
                              Text(
                                "Club Leader • in general",
                                style: TextStyle(
                                    color: Colors.grey, fontSize: 12.sp),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(),
                      SizedBox(height: 16.h),

                      Text(
                        post.content,
                        style: TextStyle(fontSize: 14.sp),
                      ),
                      SizedBox(height: 16.h),

                      // Media Attachments
                      if (post.mediaAttachments.isNotEmpty) ...[
                        _buildMediaAttachments(post.mediaAttachments),
                        SizedBox(height: 16.h),
                      ],

                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              firebaseController.likePost(post.id);
                            },
                            child: Row(
                              children: [
                                Icon(Icons.thumb_up,
                                    color: theme.colorScheme.primary,
                                    size: 16.sp),
                                SizedBox(width: 4.sp),
                                Text(
                                  '${post.likes.length} likes',
                                  style: TextStyle(
                                      color: theme.textTheme.bodySmall?.color,
                                      fontSize: 12.sp),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Icon(Icons.comment_outlined,
                              size: 20.sp, color: Colors.grey),
                          SizedBox(width: 5.w),
                          Text('${post.comments.length}',
                              style: TextStyle(fontSize: 12.sp)),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      // Display last two likers
                      Row(
                        children: [
                          likersInfo.isNotEmpty
                              ? Row(
                                  children: [
                                    Text(
                                      'Liked by',
                                      style: TextStyle(
                                          fontSize: 12.sp, color: Colors.grey),
                                    ),
                                    SizedBox(
                                      width: 10.w,
                                    ),
                                    Wrap(
                                      spacing: 8.0,
                                      children: likersInfo.map((liker) {
                                        return Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            CircleAvatar(
                                              backgroundImage:
                                                  CachedNetworkImageProvider(
                                                      liker['avatar']!,
                                                      // CacheKey optimization to prevent reloads
                                                      cacheKey:
                                                          liker['avatar']!),
                                              radius: 10.w,
                                            ),
                                            SizedBox(height: 4.0.h),
                                            Text(
                                              liker['name']!,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                )
                              : const SizedBox(),
                        ],
                      ),
                      SizedBox(height: 20.h),
                      const Divider(),
                      // Comments Section
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            "Comments",
                            style: TextStyle(
                                fontSize: 18.sp, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 10.h),
                          ...post.comments.map((comment) {
                            return CommentWidget(
                              postId: post.id,
                              comment: comment,
                              controller: firebaseController,
                            );
                          }),
                          SizedBox(height: 20.h),
                          // Add Comment Field
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: commentController,
                                  decoration: InputDecoration(
                                    hintText: 'Add a comment...',
                                    hintStyle: TextStyle(fontSize: 14.sp),
                                    border: const OutlineInputBorder(),
                                  ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              IconButton(
                                icon: Icon(Icons.send,
                                    color: theme.colorScheme.primary,
                                    size: 20.sp),
                                onPressed: () {
                                  String commentText =
                                      commentController.text.trim();
                                  if (commentText.isNotEmpty) {
                                    firebaseController.addComment(
                                        post.id, commentText);
                                    commentController.clear();
                                  } else {
                                    Get.snackbar(
                                        'Error', 'Comment cannot be empty.');
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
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
            height: 250.h,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              width: double.infinity,
              height: 250.h,
              color: Colors.grey[300],
              child: Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              width: double.infinity,
              height: 250.h,
              color: Colors.grey[300],
              child: Icon(Icons.error),
            ),
          ),
        );
      case MediaType.video:
        return Container(
          width: double.infinity,
          height: 250.h,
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
                    height: 250.h,
                    fit: BoxFit.cover,
                  ),
                ),
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(35.r),
                ),
                child: Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 50.sp,
                ),
              ),
              Positioned(
                bottom: 10.h,
                right: 10.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.videocam, color: Colors.white, size: 14.sp),
                      SizedBox(width: 6.w),
                      Text(
                        'Video',
                        style: TextStyle(color: Colors.white, fontSize: 12.sp),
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
          padding: EdgeInsets.all(20.w),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            children: [
              Icon(
                Icons.description,
                color: Colors.blue,
                size: 50.sp,
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.fileName,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (attachment.fileSize != null) ...[
                      SizedBox(height: 6.h),
                      Text(
                        _formatFileSize(attachment.fileSize!),
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  // Handle download action
                  // You can implement URL launcher here to download the file
                },
                icon: Icon(
                  Icons.download,
                  color: Colors.blue,
                  size: 24.sp,
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildMultipleMediaAttachments(List<MediaAttachment> attachments) {
    return SizedBox(
      height: 180.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: attachments.length,
        itemBuilder: (context, index) {
          MediaAttachment attachment = attachments[index];
          return Container(
            width: 150.w,
            margin: EdgeInsets.only(right: 10.w),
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
          borderRadius: BorderRadius.circular(10.r),
          child: CachedNetworkImage(
            imageUrl: attachment.url,
            width: 150.w,
            height: 180.h,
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
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (attachment.thumbnailUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: CachedNetworkImage(
                    imageUrl: attachment.thumbnailUrl!,
                    width: 150.w,
                    height: 180.h,
                    fit: BoxFit.cover,
                  ),
                ),
              Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 40.sp,
              ),
            ],
          ),
        );
      case MediaType.document:
        return Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.description,
                color: Colors.blue,
                size: 40.sp,
              ),
              SizedBox(height: 10.h),
              Text(
                attachment.fileName,
                style: TextStyle(fontSize: 12.sp),
                maxLines: 3,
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

class CommentWidget extends StatefulWidget {
  final String postId;
  final CommentModel comment;
  final PostsContoller controller;

  const CommentWidget({
    super.key,
    required this.postId,
    required this.comment,
    required this.controller,
  });

  @override
  _CommentWidgetState createState() => _CommentWidgetState();
}

class _CommentWidgetState extends State<CommentWidget> {
  bool _showReplies = false;
  final TextEditingController _replyController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(widget.comment.userAvatar),
              radius: 20.r,
            ),
            title: Text(widget.comment.userName,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.comment.comment, style: TextStyle(fontSize: 12.sp)),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _showReplies = !_showReplies;
                        });
                      },
                      child: Text(
                        "${widget.comment.replies.length} Replies",
                        style: TextStyle(color: Colors.blue, fontSize: 12.sp),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Text("•",
                        style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
                    SizedBox(width: 5.w),
                    Text(timeago.format(widget.comment.createdAt.toDate()),
                        style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
                  ],
                ),
                // Like button for comment
                Row(
                  children: [
                    InkWell(
                      onTap: () async {
                        widget.controller.toggleLikeComment(
                            widget.postId, widget.comment.id);
                      },
                      child: Icon(
                        Icons.thumb_up,
                        size: 20.sp,
                        color: widget.comment.likes.contains(
                                widget.controller.currentUser.value?.id)
                            ? theme.colorScheme.primary
                            : theme.textTheme.bodySmall?.color,
                      ),
                    ),
                    SizedBox(width: 5.w),
                    Text("${widget.comment.likes.length}",
                        style: TextStyle(fontSize: 12.sp)),
                  ],
                ),
              ],
            ),
          ),
          // Replies Section
          if (_showReplies)
            Padding(
              padding: EdgeInsets.only(left: 40.w),
              child: Column(
                children: [
                  // Display existing replies
                  ...widget.comment.replies.map((reply) {
                    return ReplyWidget(
                      postId: widget.postId,
                      parentCommentId: widget.comment.id,
                      reply: reply,
                      controller: widget.controller,
                    );
                  }),
                  SizedBox(height: 10.h),
                  // Add Reply Field
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _replyController,
                          decoration: InputDecoration(
                            hintText: 'Add a reply...',
                            hintStyle: TextStyle(fontSize: 12.sp),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      SizedBox(width: 5.w),
                      IconButton(
                        icon: Icon(Icons.send,
                            color: theme.colorScheme.primary, size: 20.sp),
                        onPressed: () {
                          String replyText = _replyController.text.trim();
                          if (replyText.isNotEmpty) {
                            widget.controller.addReply(
                                widget.postId, widget.comment.id, replyText);
                            _replyController.clear();
                          } else {
                            // Get.snackbar('Error', 'Reply cannot be empty.');
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ReplyWidget extends StatefulWidget {
  final String postId;
  final String parentCommentId;
  final CommentModel reply;
  final PostsContoller controller;

  const ReplyWidget({
    super.key,
    required this.postId,
    required this.parentCommentId,
    required this.reply,
    required this.controller,
  });

  @override
  _ReplyWidgetState createState() => _ReplyWidgetState();
}

class _ReplyWidgetState extends State<ReplyWidget> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundImage: NetworkImage(widget.reply.userAvatar),
              radius: 18.r,
            ),
            title: Text(widget.reply.userName,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.sp)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.reply.comment, style: TextStyle(fontSize: 12.sp)),
                Row(
                  children: [
                    // GestureDetector(
                    //   onTap: () {
                    //     // Possibly show further nested replies
                    //   },
                    //   child: Text("1 Reply",
                    //       style:
                    //           TextStyle(color: Colors.blue, fontSize: 12.sp)),
                    // ),
                    // SizedBox(width: 10.w),
                    // Text("•",
                    //     style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
                    // SizedBox(width: 5.w),
                    Text(timeago.format(widget.reply.createdAt.toDate()),
                        style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
                  ],
                ),
                // Like button for reply
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        widget.controller.toggleLikeReply(widget.postId,
                            widget.parentCommentId, widget.reply.id);
                      },
                      child: Icon(
                        Icons.thumb_up,
                        size: 20.sp,
                        color: widget.reply.likes.contains(
                                widget.controller.currentUser.value?.id)
                            ? theme.colorScheme.primary
                            : theme.textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
