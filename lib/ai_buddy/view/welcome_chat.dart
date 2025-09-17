import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/ai_buddy/view/chat_screen.dart';
import 'package:swappin_numbers/ai_buddy/view/image_search.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/view/write_dispute.dart';
import 'package:swappin_numbers/frat_houuse/controller/frat_house_controller.dart';

import '../../profile/controller/profile_controller.dart';
import '../../stripe/view/subscription_screen.dart';

class WelcomeChatScreen extends StatefulWidget {
  const WelcomeChatScreen({super.key});

  @override
  State<WelcomeChatScreen> createState() => _WelcomeChatScreenState();
}

class _WelcomeChatScreenState extends State<WelcomeChatScreen> {
  final PostsContoller postsContoller = Get.find<PostsContoller>();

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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              SizedBox(height: 20.h),
              Center(
                child: Text(
                  "Welcome to ChatAI",
                  // textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: 5.h),
              Center(
                child: Text(
                  "Your Personal AI Assistance",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.neutralText,
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // Main Card
              Row(
                children: [
                  Container(
                    width: 185.w,
                    height: 270.h,
                    padding: EdgeInsets.all(15.w),
                    decoration: BoxDecoration(
                      image: const DecorationImage(
                          image: AssetImage('assets/images/ai_1.png'),
                          fit: BoxFit.contain),
                      borderRadius: BorderRadius.circular(12.r),
                      // backgroundBlendMode: BlendMode.,
                      // color: Colors.blue.shade100,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Image.asset(
                          'assets/images/chat_ai.png',
                          width: 40.w,
                          height: 40.h,
                        ),
                        Text(
                          "Hi! I am Your Personal Assistant \nThe Wizard\nLet’s Start Writing Your Dispute Letters",
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Container(
                          width: 127.w,
                          height: 34.h,
                          decoration: BoxDecoration(
                              gradient: AppColors.primaryButtonGradient,
                              borderRadius: BorderRadius.circular(100.r)),
                          child: ElevatedButton(
                            onPressed: () {
                              if ((postsContoller
                                      .currentUser.value!.isSubscribed &
                                  postsContoller.currentUser.value!
                                      .isSubscribedWithCourses)|| postsContoller.currentUser.value?.hasFreeTrial==true) {
                                Get.to(() => const DisputeDetailsScreen());
                              } else {
                                _showConfirmationDialog();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.withOpacity(0),
                              elevation: 0,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.w, vertical: 0.h),
                            ),
                            child: Row(
                              children: [
                                Text('Start Writing',
                                    style: TextStyle(
                                        fontSize: 12.sp, color: Colors.white)),
                                SizedBox(
                                  width: 10.w,
                                ),
                                CircleAvatar(
                                    radius: 10.r,
                                    backgroundColor: Colors.white,
                                    child: Icon(
                                      Icons.arrow_outward_rounded,
                                      color: Colors.black,
                                      size: 15.r,
                                    ))
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildIconButton(
                        icon: Icons.chat,
                        label: "Start new Chat",
                        onPressed: () {
                          if ((postsContoller.currentUser.value!.isSubscribed &
                              postsContoller
                                  .currentUser.value!.isSubscribedWithCourses)|| postsContoller.currentUser.value?.hasFreeTrial==true) {
                            Get.to(() => const ChatScreen());
                          } else {
                            _showConfirmationDialog();
                          }
                        },
                      ),
                      _buildIconButton(
                        icon: Icons.image_search,
                        label: "Search by Image",
                        onPressed: () {
                          if ((postsContoller.currentUser.value!.isSubscribed &
                              postsContoller
                                  .currentUser.value!.isSubscribedWithCourses)|| postsContoller.currentUser.value?.hasFreeTrial==true) {
                            Get.to(const GPTImageSearchScreen());
                          } else {
                            _showConfirmationDialog();
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20.h),

              // // Icon Buttons

              SizedBox(height: 20.h),

              // Category Section
              // Text(
              //   "Category",
              //   textAlign: TextAlign.start,
              //   style: TextStyle(
              //     fontSize: 18.sp,
              //     fontWeight: FontWeight.bold,
              //   ),
              // ),
              // SizedBox(height: 10.h),
              // Wrap(
              //   spacing: 10.w,
              //   runSpacing: 10.h,
              //   children: [
              //     _buildCategoryChip("Education", 'assets/images/teacher.png'),
              //     _buildCategoryChip("Health", 'assets/images/health.png'),
              //     _buildCategoryChip("Growth", 'assets/images/trend-up.png'),
              //     _buildCategoryChip(
              //         "Finance", 'assets/images/money-recive.png'),
              //     _buildCategoryChip(
              //         "Marketing", 'assets/images/volume-low.png'),
              //     _buildCategoryChip(
              //         "Entertainment", 'assets/images/music.png'),
              //     _buildCategoryChip("Travel", 'assets/images/airplane.png'),
              //     _buildCategoryChip("Relationship", 'assets/images/heart.png'),
              //     _buildCategoryChip(
              //         "Personal", 'assets/images/user-search.png'),
              //   ],
              // ),
              SizedBox(
                height: 0.2.sh,
              ),
              Container(
                // decoration: ,
                child: ElevatedButton(
                  onPressed: () {
                    if ((postsContoller.currentUser.value!.isSubscribed &
                        postsContoller
                            .currentUser.value!.isSubscribedWithCourses)|| postsContoller.currentUser.value?.hasFreeTrial==true) {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) {
                          return const ChatScreen();
                        },
                      ));
                    } else {
                      _showConfirmationDialog();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButtonColor,
                    minimumSize: Size(double.infinity, 50.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/message.png',
                        color: Colors.white,
                        fit: BoxFit.contain,
                        scale: 20,
                      ),
                      SizedBox(
                        width: 10.w,
                      ),
                      Text(
                        'Start Chat',
                        style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(
                height: 40.h,
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton(
      {required IconData icon,
      required String label,
      required VoidCallback onPressed}) {
    return Padding(
      padding: EdgeInsets.all(8.0.r),
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 145.w,
          height: 119.h,
          padding: EdgeInsets.all(10.r),
          decoration: BoxDecoration(
              color: const Color(0xFFEFEFEF),
              borderRadius: BorderRadius.circular(12.r)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                  alignment: Alignment.topLeft,
                  child: CircleAvatar(
                      radius: 20.r,
                      backgroundColor: AppColors.primaryButtonColor,
                      child: Icon(
                        icon,
                        size: 20.w,
                        color: Colors.white,
                      ))),
              SizedBox(height: 5.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    width: 80.w,
                    child: Text(
                      label,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryButtonColor),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward,
                    size: 20.w,
                    color: AppColors.primaryButtonColor,
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String label, String source) {
    return Container(
        height: 35.h,
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
            border: Border.all(width: 1.w, color: AppColors.neutralText),
            borderRadius: BorderRadius.circular(8.r)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              source,
              color: AppColors.neutralText,
              fit: BoxFit.contain,
            ),
            SizedBox(
              width: 5.r,
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.neutralText,
              ),
            ),
          ],
        ));
  }
}
