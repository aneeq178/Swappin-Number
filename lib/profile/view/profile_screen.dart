// lib/profile/view/profile_screen.dart

import 'dart:convert';
import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auditorium/auditorium_home.dart';
import 'package:swappin_numbers/auditorium/my_cart_screen.dart';
import 'package:swappin_numbers/auth/controller/auth_controller.dart';
import 'package:swappin_numbers/auth/model/User_model.dart';
import 'package:swappin_numbers/common/admin_nav_bar.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/dean_office/view/statics_screen.dart';
import 'package:swappin_numbers/frat_houuse/controller/frat_house_controller.dart';
import 'package:swappin_numbers/frat_houuse/view/posts_feed.dart';
import 'package:swappin_numbers/profile/view/profile_detail_screen.dart';
import 'package:swappin_numbers/referal/view/referal_main_view.dart';
import 'package:swappin_numbers/stripe/view/subscription_screen.dart';
import '../../constants/colors.dart';
import '../../dean_office/view/user_disputes_screen.dart';
import '../controller/profile_controller.dart';
import 'privacy_policy.dart';
import 'terms_and_conditions.dart';
import 'content_settings_screen.dart';
import 'account_deletion_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController profileController = Get.put(ProfileController());

  @override
  void initState() {
    super.initState();
    // Force refresh user data on profile screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshUserData();
    });
  }

  Future<void> _refreshUserData() async {
    try {
      log('Manually refreshing user data in profile screen');
      await profileController.fetchUser();
    } catch (e) {
      log('Error refreshing user data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = Get.find<AuthController>();

    final userId = FirebaseAuth.instance.currentUser!.uid;

    // @override
    // void initState() {
    //   super.initState();
    //   log("sub id " + userSubId);
    // }

    return Scaffold(
      appBar: AppBar(
        title: Text('Swappin Numbers',
            style: TextStyle(
              color: AppColors.primaryButtonColor,
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
            )),
      ),
      body: Obx(() {
        if (profileController.isLoading.value) {
          return Center(child: CustomLoadingIndicator(size: 25.w));
        }

        if (profileController.userModel.value == null) {
          return const Center(child: Text('No user data found.'));
        }

        final user = profileController.userModel.value!;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // User profile
                Container(
                  padding: EdgeInsets.all(20.h),
                  // height: 180.h,
                  width: 1.sw,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // User image
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => ProfileDetailScreen(),
                          ));
                        },
                        child: CircleAvatar(
                          radius: 30,
                          backgroundImage: NetworkImage(user.userAvatar),
                        ),
                      ),
                      SizedBox(width: 60.w),

                      Text(
                        user.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(user.email), // Displaying email
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                // Content section
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8.h),
                        child: const Text('CONTENT',
                            style:
                                TextStyle(fontSize: 18, color: Colors.black54)),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => StatsScreen(),
                              ));
                        },
                        child: GestureDetector(
                          onTap: () {
                            Get.to(const CustomNavBar());
                          },
                          child: const ListTile(
                            leading: Icon(Icons.dashboard),
                            title: Text('Dashboard',
                                style: TextStyle(color: Colors.black54)),
                            trailing: Icon(Icons.arrow_forward_ios),
                          ),
                        ),
                      ),
                      // const ListTile(
                      //   leading: Icon(Icons.analytics),
                      //   title: Text('Analytics',
                      //       style: TextStyle(color: Colors.black54)),
                      //   trailing: Icon(Icons.arrow_forward_ios),
                      // ),
                      // const ListTile(
                      //   leading: Icon(Icons.document_scanner_outlined),
                      //   title: Text('Dispute letter template',
                      //       style: TextStyle(color: Colors.black54)),
                      //   trailing: Icon(Icons.arrow_forward_ios),
                      // ),
                      GestureDetector(
                        onTap: () {
                          Get.to(const PostsFeed(
                            isAutomaticallyImplyLeading: true,
                          ));
                        },
                        child: const ListTile(
                          leading: Icon(Icons.house),
                          title: Text('The Frat House',
                              style: TextStyle(color: Colors.black54)),
                          trailing: Icon(Icons.arrow_forward_ios),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => UserDisputesScreen(),
                          ));
                        },
                        child: const ListTile(
                          leading: Icon(Icons.admin_panel_settings),
                          title: Text('View Disputes',
                              style: TextStyle(color: Colors.black54)),
                          trailing: Icon(Icons.arrow_forward_ios),
                        ),
                      ),

                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => const MembershipScreen(),
                          ));
                        },
                        child: const ListTile(
                          leading: Icon(Icons.payment),
                          title: Text('Subscriptions',
                              style: TextStyle(color: Colors.black54)),
                          trailing: Icon(Icons.arrow_forward_ios),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => ReferralOverviewScreen(),
                          ));
                        },
                        child: const ListTile(
                          leading: Icon(Icons.person_add),
                          title: Text('Referals',
                              style: TextStyle(color: Colors.black54)),
                          trailing: Icon(Icons.arrow_forward_ios),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                // Preferences section
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(8.h),
                        child: const Text('PREFERENCES',
                            style:
                                TextStyle(fontSize: 18, color: Colors.black54)),
                      ),
                      // const ListTile(
                      //   leading: Icon(Icons.language),
                      //   title: Text('Language',
                      //       style: TextStyle(color: Colors.black54)),
                      //   trailing: Text('English'),
                      // ),
                      // const ListTile(
                      //   leading: Icon(Icons.brightness_medium),
                      //   title: Text('Dark mode',
                      //       style: TextStyle(color: Colors.black54)),
                      //   // trailing: Switch(),
                      // ),
                      // const ListTile(
                      //   leading: Icon(Icons.notifications),
                      //   title: Text('Notification',
                      //       style: TextStyle(color: Colors.black54)),
                      //   // trailing: Switch(),
                      // ),
                      ListTile(
                        leading: const Icon(Icons.content_cut),
                        title: const Text('Content Moderation',
                            style: TextStyle(color: Colors.black54)),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const ContentSettingsScreen(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.privacy_tip),
                        title: const Text('Privacy Policy',
                            style: TextStyle(color: Colors.black54)),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const PrivacyPolicyScreen(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.edit_document),
                        title: const Text('Terms and Conditions',
                            style: TextStyle(color: Colors.black54)),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const TermsOfService(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.delete_forever),
                        title: const Text('Delete Account',
                            style: TextStyle(color: Colors.redAccent)),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Get.toNamed('/account-deletion');
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.logout),
                        title: const Text('Logout',
                            style: TextStyle(color: Colors.black54)),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          auth.logOut();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
