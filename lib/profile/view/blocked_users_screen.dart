import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/frat_houuse/controller/moderation_controller.dart';
import 'package:swappin_numbers/frat_houuse/controller/frat_house_controller.dart';
import 'package:swappin_numbers/frat_houuse/models/moderation_model.dart';
import 'package:swappin_numbers/auth/model/User_model.dart';

class BlockedUsersScreen extends StatelessWidget {
  const BlockedUsersScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ModerationController moderationController = Get.find<ModerationController>();
    final PostsContoller postsController = Get.find<PostsContoller>();
    final theme = Theme.of(context);
    
    // Force refresh of blocked users when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (moderationController.currentUser.value != null) {
        moderationController.fetchBlockedUsers(moderationController.currentUser.value!.id);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Blocked Users'),
        elevation: 0,
      ),
      body: Obx(() {
        if (moderationController.isLoading.value) {
          return Center(child: CustomLoadingIndicator(size: 25.w));
        }

        if (moderationController.blockedUsers.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.block, size: 48.sp, color: theme.colorScheme.secondary),
                SizedBox(height: 16.h),
                Text(
                  'You haven\'t blocked any users',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: theme.textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: moderationController.blockedUsers.length,
          itemBuilder: (context, index) {
            BlockedUser blockedUser = moderationController.blockedUsers[index];
            // Use FutureBuilder with the postsController's getUserById method
            return FutureBuilder<UserModel?>(
              future: postsController.getUserById(blockedUser.blockedUserId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const ListTile(
                    leading: CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    title: Text('Loading...'),
                  );
                }
                
                UserModel? user = snapshot.data;
                
                // Handle case when user data couldn't be found
                final userName = user?.name ?? 'Unknown User';
                final userAvatar = user?.userAvatar ?? '';
                final userId = blockedUser.blockedUserId;
                
                return Card(
                  margin: EdgeInsets.only(bottom: 12.h),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: userAvatar.isNotEmpty 
                          ? NetworkImage(userAvatar) 
                          : null,
                      child: userAvatar.isEmpty ? Icon(Icons.person) : null,
                    ),
                    title: Text(userName),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Blocked on ${blockedUser.blockedAt.toDate().toString().split(' ')[0]}',
                          style: TextStyle(fontSize: 12.sp),
                        ),
                        if (user == null)
                          Text(
                            'User ID: $userId',
                            style: TextStyle(fontSize: 10.sp, color: theme.textTheme.bodySmall?.color),
                          ),
                      ],
                    ),
                    trailing: TextButton.icon(
                      icon: Icon(Icons.remove_circle, color: theme.colorScheme.error),
                      label: Text('Unblock', style: TextStyle(color: theme.colorScheme.error)),
                      onPressed: () async {
                        await moderationController.unblockUser(blockedUser.blockedUserId);
                      },
                    ),
                  ),
                );
              },
            );
          },
        );
      }),
    );
  }
} 