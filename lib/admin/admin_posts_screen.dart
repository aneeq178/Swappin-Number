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
              Text(
                "Posted on: ${DateFormat('MM/dd/yy').format(widget.postModel.createdAt.toDate())}",
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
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
                            InkWell(
                              onTap: () {
                                adminController.updatePostStatus(
                                    widget.postModel.id, PostStatus.rejected);
                              },
                              child: Container(
                                height: 45,
                                width: 100,
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppColors.primaryButtonColor,
                                        width: 2),
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(10))),
                                child: const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Icon(
                                      Icons.close,
                                      color: Colors.blue,
                                    ),
                                    Text('Reject',
                                        style: TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            InkWell(
                              onTap: () {
                                adminController.updatePostStatus(
                                    widget.postModel.id, PostStatus.approved);
                              },
                              child: Container(
                                height: 45.h,
                                width: 100.w,
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppColors.primaryButtonColor,
                                        width: 2),
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(10))),
                                child: const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Icon(
                                      Icons.done,
                                      color: Colors.blue,
                                    ),
                                    Text('Approve',
                                        style: TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ),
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
