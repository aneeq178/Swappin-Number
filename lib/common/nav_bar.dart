import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:swappin_numbers/admin/view/admin_posts_screen.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/ai_buddy/view/welcome_chat.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/common/user_activity_service.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/auditorium/auditorium_home.dart';
import 'package:swappin_numbers/dean_office/dean_no_activity_screen.dart';
import 'package:swappin_numbers/dean_office/view/dean_zero_activity_screen.dart';
import 'package:swappin_numbers/dean_office/view/further_credit_report.dart';
import 'package:swappin_numbers/frat_houuse/view/posts_feed.dart';
import 'package:swappin_numbers/profile/view/profile_screen.dart';

class CustomNavBar extends StatefulWidget {
  final int initialPage;
  const CustomNavBar({super.key, this.initialPage = 0});

  @override
  State<CustomNavBar> createState() => _CustomNavBarState();
}

class _CustomNavBarState extends State<CustomNavBar> {
  late int _page;
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    
    // Set the initial page from the constructor or from arguments
    final args = Get.arguments;
    if (args != null && args is int) {
      _page = args;
    } else {
      _page = widget.initialPage;
    }

    // Initialize pages after AppData is loaded
    _initializePages();
  }
  
  Future<void> _refreshAppData() async {
    // Reload data from shared preferences when needed
    await AppData.shared.loadFromSharedPreferences();
    if (mounted) {
      setState(() {
        // Refresh UI
        _initializePages();
      });
    }
  }
  
  void _initializePages() {
    // Check AppData to determine which screen to show for Dean Office
    final deanScreen = AppData.shared.rawTextList.isNotEmpty || AppData.shared.date != null
        ? FurtherCreditReport()
        : DeanOfficeNoActivity();
    
    _pages = [
      const Auditorium(),
      deanScreen,
      const WelcomeChatScreen(),
      const PostsFeed(
        isAutomaticallyImplyLeading: false,
      ),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // Update pages dynamically if needed
    _initializePages();
    
    return Scaffold(
      body: _pages[_page],
      bottomNavigationBar: CurvedNavigationBar(
        index: _page,
        items: [
          CurvedNavigationBarItem(
            child: Image.asset(
              'assets/images/home.png',
              width: 24.w,
              height: 24.h,
              color: _page == 0 ? AppColors.primaryButtonColor : Colors.black,
            ),
            label: 'Auditorium',
            labelStyle: TextStyle(
              fontSize: 10.sp,
              color: _page == 0 ? AppColors.primaryButtonColor : Colors.black,
            ),
          ),
          CurvedNavigationBarItem(
            child: Image.asset(
              'assets/images/dean.png',
              width: 24.w,
              height: 24.h,
              color: _page == 1 ? AppColors.primaryButtonColor : Colors.black,
            ),
            label: 'Dean Office',
            labelStyle: TextStyle(
              fontSize: 10.sp,
              color: _page == 1 ? AppColors.primaryButtonColor : Colors.black,
            ),
          ),
          CurvedNavigationBarItem(
            child: Image.asset(
              'assets/images/message.png',
              width: 24.w,
              height: 24.h,
              color: _page == 2 ? AppColors.primaryButtonColor : Colors.black,
            ),
            label: 'Chat',
            labelStyle: TextStyle(
              fontSize: 10.sp,
              color: _page == 2 ? AppColors.primaryButtonColor : Colors.black,
            ),
          ),
          CurvedNavigationBarItem(
            child: Image.asset(
              'assets/images/frat.png',
              width: 24.w,
              height: 24.h,
              color: _page == 3 ? AppColors.primaryButtonColor : Colors.black,
            ),
            label: 'Frat House',
            labelStyle: TextStyle(
              fontSize: 10.sp,
              color: _page == 3 ? AppColors.primaryButtonColor : Colors.black,
            ),
          ),
          CurvedNavigationBarItem(
            child: Image.asset(
              'assets/images/tabler_user.png',
              width: 24.w,
              height: 24.h,
              color: _page == 4 ? AppColors.primaryButtonColor : Colors.black,
            ),
            label: 'Personal',
            labelStyle: TextStyle(
              fontSize: 10.sp,
              color: _page == 4 ? AppColors.primaryButtonColor : Colors.black,
            ),
          ),
        ],
        color: Colors.white,
        buttonBackgroundColor: Colors.white,
        backgroundColor: Colors.black.withOpacity(0.1),
        animationCurve: Curves.easeInOut,
        animationDuration: const Duration(milliseconds: 500),
        onTap: (index) async {
          // If selecting Dean Office tab, refresh data first
          if (index == 1 && _page != 1) {
            await _refreshAppData();
          }
          
          // If navigating to home screen (Auditorium), mark user as active
          if (index == 0) {
            try {
              // Get the lazy-loaded service (this will initialize it if not already done)
              final userActivityService = Get.find<UserActivityService>();
              await userActivityService.setUserActive();
            } catch (e) {
              // Service might not be available yet, which is okay
              print('UserActivityService not available: $e');
            }
          }
          
          setState(() {
            _page = index;
          });
        },
      ),
    );
  }
}
