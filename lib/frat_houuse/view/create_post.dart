// lib/screens/create_post.dart
import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/stripe/view/subscription_screen.dart';

import '../../auth/model/User_model.dart';
import '../../constants/colors.dart';
import '../controller/frat_house_controller.dart';

class CreatePost extends StatefulWidget {
  const CreatePost({super.key});

  @override
  State<CreatePost> createState() => _CreatePostState();
}

class _CreatePostState extends State<CreatePost> {
  final PostsContoller firebaseController = Get.find<PostsContoller>();
  final TextEditingController _postController = TextEditingController();
  String dropdownValue = 'Anyone';
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String avatar = '';
  String name = '';
  bool _isTextEmpty = true;

  void getUserById() async {
    log('in get user');
    try {
      UserModel? user =
          await firebaseController.getUserById(_auth.currentUser!.uid);
      // log(user!.email);
      // log(user.userAvatar);
      if (user!.userAvatar.isNotEmpty) {
        setState(() {
          avatar = user.userAvatar;
          name = user.name;
        });
        // log('avatar ' + avatar);
      } else {
        setState(() {
          avatar = firebaseController.currentUser.value!.userAvatar;
          name = firebaseController.currentUser.value!.email;
        });
      }
    } catch (e) {
      log(e.toString());
    }
  }

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.all(20.0.r),
                  child: Text(
                    "You have not purchased any Subscription!!!",
                    style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.neutralText,
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 32.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: CupertinoButton(
                    color: AppColors.primaryButtonColor,
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const MembershipScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Subscribe Now!',
                      style: TextStyle(fontSize: 16.sp, color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close the dialog
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryButtonColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      'Go Back',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.primaryButtonColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    getUserById();
    _postController.addListener(_updateButtonColor);
  }

  @override
  void dispose() {
    _postController.removeListener(_updateButtonColor);
    _postController.dispose();
    super.dispose();
  }

  void _updateButtonColor() {
    setState(() {
      _isTextEmpty = _postController.text.trim().isEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    log(avatar);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Create Post', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () {
                if (firebaseController.currentUser.value!.isSubscribed &
                    firebaseController.currentUser.value!.isSubscribedWithCourses) {
                  String content = _postController.text.trim();
                  if (content.isNotEmpty) {
                    firebaseController.createPost(
                      content,
                      avatar,
                    );
                  } else {
                    Get.snackbar('Error', 'Post cannot be empty.');
                  }
                } else {
                  _showConfirmationDialog();
                }
              },
              child: Text('Post', style: TextStyle(fontSize: 16.sp, color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: _isTextEmpty ? Colors.grey : AppColors.primaryButtonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Profile Picture
                Obx(() {
                  if (firebaseController.currentUser.value == null) {
                    return CircleAvatar(
                      radius: 20.w,
                      backgroundImage: const NetworkImage(
                          'https://via.placeholder.com/150'), // Placeholder image
                    );
                  } else {
                    return CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(
                          firebaseController.currentUser.value!.userAvatar),
                    );
                  }
                }),
                SizedBox(width: 10.h),
                // Dropdown for "Anyone"
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 16.sp,
                  ),
                )
              ],
            ),
            SizedBox(height: 20.h),
            // Text Field for "Share your thoughts"
            Expanded(
              child: TextField(
                controller: _postController,
                maxLines: null,
                decoration: InputDecoration(
                  hintText: 'Share your thoughts...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(fontSize: 18.sp),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
