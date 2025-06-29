import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:swappin_numbers/admin/controllers/admin_controller.dart';
import 'package:swappin_numbers/auth/model/User_model.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/frat_houuse/models/post_model.dart';
import 'package:swappin_numbers/onboarding_screens/on_boarding.dart';

import 'admin_content_management_screen.dart';

class AdminPostsFeed extends StatefulWidget {
  const AdminPostsFeed({super.key});

  @override
  State<AdminPostsFeed> createState() => _PostsFeedState();
}

class _PostsFeedState extends State<AdminPostsFeed> {
  final AdminController postsController = Get.find<AdminController>();

  void _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.of(context).push(MaterialPageRoute(
        builder: (context) {
          return const OnBoardingScreens();
        },
      ));
      log('User logged out successfully');
    } catch (e) {
      log('Logout failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu, color: Colors.black),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: const Text(
          'Posts for Approval',
          style: TextStyle(color: Colors.black),
        ),
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(
                FirebaseAuth.instance.currentUser?.displayName ?? 'Admin',
              ),
              accountEmail: Text(
                FirebaseAuth.instance.currentUser?.email ?? '',
              ),
              currentAccountPicture: CircleAvatar(
                backgroundImage: NetworkImage(
                  FirebaseAuth.instance.currentUser?.photoURL ??
                      'https://via.placeholder.com/150',
                ),
              ),
              decoration: const BoxDecoration(
                color: AppColors.primaryButtonColor,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.manage_accounts),
              title: const Text('Manage Content'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Get.to(() => const AdminContentManagementScreen());
              },
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<PostModel>>(
        stream: postsController.getPostsStream(),
        builder: (context, snapshot) {
          return snapshot.data == null
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: EdgeInsets.all(16.sp),
                        itemCount: snapshot.data?.length,
                        itemBuilder: (context, index) {
                          return ActivityPost(
                            postModel: snapshot.data![index],
                          );
                        },
                      ),
                      SizedBox(height: 20.h),
                    ],
                  ),
                );
        },
      ),
    );
  }
}

class ActivityPost extends StatefulWidget {
  const ActivityPost({super.key, required this.postModel});
  final PostModel postModel;
  @override
  State<ActivityPost> createState() => _ActivityPostState();
}

class _ActivityPostState extends State<ActivityPost> {
  final AdminController adminController = Get.find<AdminController>();
  @override
  void initState() {
    log('status =======${widget.postModel.status}');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Card(
        color: Colors.white,
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundImage: NetworkImage(widget.postModel.userAvatar),
                    radius: 25,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.postModel.userName,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                widget.postModel.content,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        size: 18.sp,
                        color: Colors.blue,
                      ),
                      Column(
                        children: [
                          const Text(
                            "   Posted on:",
                            style: TextStyle(fontSize: 14),
                          ),
                          Text(
                            "   ${DateFormat('MM/dd/yy').format(widget.postModel.createdAt.toDate())}",
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                  widget.postModel.status == PostStatus.approved
                      ? const Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Approved',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                                fontSize: 16),
                          ),
                        )
                      : widget.postModel.status == PostStatus.rejected
                          ? const Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                'Rejected',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red,
                                    fontSize: 16),
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () {
                                    adminController.updatePostStatus(
                                        widget.postModel.id,
                                        PostStatus.rejected);
                                  },
                                  icon: Icon(Icons.close,
                                      color: AppColors.primaryButtonColor,
                                      size: 18.sp),
                                  label: Text('Reject',
                                      style: TextStyle(
                                          fontSize: 14.sp,
                                          color: AppColors.primaryButtonColor,
                                          fontWeight: FontWeight.w600)),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                        color: AppColors.primaryButtonColor
                                            .withOpacity(0.7),
                                        width: 1.5),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 16.w, vertical: 10.h),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    adminController.updatePostStatus(
                                        widget.postModel.id,
                                        PostStatus.approved);
                                  },
                                  icon: Icon(Icons.check,
                                      color: Colors.white, size: 18.sp),
                                  label: Text('Approve',
                                      style: TextStyle(
                                          fontSize: 14.sp,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        AppColors.primaryButtonColor,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 16.w, vertical: 10.h),
                                  ),
                                ),
                              ],
                            ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
