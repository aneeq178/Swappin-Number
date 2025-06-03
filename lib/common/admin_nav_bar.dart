import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swappin_numbers/constants/colors.dart';
import '../admin/admin_content_upload_screen.dart';
import '../admin/admin_disputes_screen.dart';
// import '../admin/view/admin_posts_screen.dart';
import '../admin/admin_posts_screen.dart';
import '../admin/user_management.dart';

class AdminNavBar extends StatefulWidget {
  const AdminNavBar({super.key});

  @override
  State<AdminNavBar> createState() => _AdminNavBarState();
}

class _AdminNavBarState extends State<AdminNavBar> {
  int _page = 0;

  final List<Widget> _pages = [
    // StatsScreen(),
    AdminUploadContentScreen(),
    const AdminDisputesScreen(),
    const AdminPostsFeed(),
    const UserManagementScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_page],
      bottomNavigationBar: CurvedNavigationBar(
        index: _page,
        items: [
          // CurvedNavigationBarItem(
          //   child: Image.asset(
          //     'assets/images/home.png',
          //     width: 24.w,
          //     height: 24.h,
          //     color: _page == 0 ? AppColors.primaryButtonColor : Colors.black,
          //   ),
          //   label: 'Stats',
          //   labelStyle: TextStyle(
          //     fontSize: 10.sp,
          //     color: _page == 0 ? AppColors.primaryButtonColor : Colors.black,
          //   ),
          // ),
          CurvedNavigationBarItem(
            child: Image.asset(
              'assets/images/message.png',
              width: 24.w,
              height: 24.h,
              color: _page == 0 ? AppColors.primaryButtonColor : Colors.black,
            ),
            label: 'Content',
            labelStyle: TextStyle(
              fontSize: 10.sp,
              color: _page == 0 ? AppColors.primaryButtonColor : Colors.black,
            ),
          ),
          CurvedNavigationBarItem(
            child: Icon(
              Icons.description_outlined,
              size: 24.h,
              color: _page == 1 ? AppColors.primaryButtonColor : Colors.black,
            ),
            label: 'Disputes',
            labelStyle: TextStyle(
              fontSize: 10.sp,
              color: _page == 1 ? AppColors.primaryButtonColor : Colors.black,
            ),
          ),
          CurvedNavigationBarItem(
            child: Image.asset(
              'assets/images/frat.png',
              width: 24.w,
              height: 24.h,
              color: _page == 2 ? AppColors.primaryButtonColor : Colors.black,
            ),
            label: 'Posts',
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
            label: 'Users',
            labelStyle: TextStyle(
              fontSize: 10.sp,
              color: _page == 3 ? AppColors.primaryButtonColor : Colors.black,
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
