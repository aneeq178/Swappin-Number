import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swappin_numbers/add_book.dart';
import 'package:swappin_numbers/admin/admin_content_upload_screen.dart';
import 'package:swappin_numbers/admin/admin_posts_screen.dart';
// import 'package:swappin_numbers/admin/view/admin_posts_screen.dart';
import 'package:swappin_numbers/ai_buddy/view/welcome_chat.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/auditorium/auditorium_home.dart';
import 'package:swappin_numbers/dean_office/dean_no_activity_screen.dart';
import 'package:swappin_numbers/dean_office/view/credit_report.dart';
import 'package:swappin_numbers/dean_office/view/further_credit_report.dart';
import 'package:swappin_numbers/frat_houuse/view/posts_feed.dart';
import 'package:swappin_numbers/profile/view/profile_screen.dart';
import 'package:swappin_numbers/profile/view/profile_detail_screen.dart';

class CustomNavBar extends StatefulWidget {
  const CustomNavBar({super.key});

  @override
  State<CustomNavBar> createState() => _CustomNavBarState();
}

class _CustomNavBarState extends State<CustomNavBar> {
  int _page = 0;

  final List<Widget> _pages = [
    const Auditorium(),
    AppData.shared.date == null
        ? DeanOfficeNoActivity()
        : FurtherCreditReport(),
    const WelcomeChatScreen(),
    const PostsFeed(
      isAutomaticallyImplyLeading: false,
    ),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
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
        onTap: (index) {
          setState(() {
            _page = index;
          });
        },
      ),
    );
  }
}
