import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_echarts/flutter_echarts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auth/model/User_model.dart'; // Assuming UserModel is here
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/common/user_activity_service.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'dart:convert';

import '../onboarding_screens/on_boarding.dart';
import 'admin_content_management_screen.dart'; // For jsonEncode in Echarts
import 'view_all_users_screen.dart'; // Import the new screen

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  String _selectedTimeFilter = '1 week'; // Default filter
  List<UserModel> _users = [];
  bool _isLoading = true;
  String? _error;

  // Placeholder for active user stats - you'll need to define how to calculate this
  Map<String, int> _activeUsersWeekly = {};
  // Placeholder for analytics data - replace with actual calculations
  int _totalUsers = 0;
  int _totalMonthly = 0;
  int _totalAnnual = 0;
  int _totalNotSubscribed = 0;
  double _monthlyPercentage = 0;
  double _annualPercentage = 0;
  double _notSubscribedPercentage = 0;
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
  void initState() {
    super.initState();
    _fetchUsersAndStats();
  }

  Future<void> _fetchUsersAndStats() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final querySnapshot =
          await FirebaseFirestore.instance.collection('users').get();
      if (!mounted) return;
      final users = querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();

      _users = users;
      _totalUsers = users.length;
      _totalMonthly = users.where((u) => u.subscriptionType == 'months').length;
      _totalAnnual = users.where((u) => u.subscriptionType == 'years').length;
      _totalNotSubscribed = users
          .where((u) => u.subscriptionType.isEmpty || u.subscriptionType == '')
          .length;

      if (_totalUsers > 0) {
        _monthlyPercentage = (_totalMonthly / _totalUsers) * 100;
        _annualPercentage = (_totalAnnual / _totalUsers) * 100;
        _notSubscribedPercentage = (_totalNotSubscribed / _totalUsers) * 100;
      } else {
        _monthlyPercentage = 0;
        _annualPercentage = 0;
        _notSubscribedPercentage = 0;
      }

      // Get real active users data based on selected time filter
      int days = _getDaysFromFilter(_selectedTimeFilter);
      _activeUsersWeekly =
          await UserActivityService.getActiveUsersForTimeRange(days);

      // Clean up inactive users
      await UserActivityService.cleanupInactiveUsers();

      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      log('Error fetching users and stats: $e');
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  int _getDaysFromFilter(String filter) {
    switch (filter) {
      case '1 week':
        return 7;
      case '30 days':
        return 30;
      case '60 days':
        return 60;
      case '90 days':
        return 90;
      case '120 days':
        return 120;
      default:
        return 7;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: Center(
            child: CustomLoadingIndicator(
          size: 25.w,
        )),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: _buildAppBar(),
        body: Center(
            child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(_error!, textAlign: TextAlign.center),
        )),
      );
    }

    return Scaffold(
      appBar: _buildAppBar(),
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
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('View All Users'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Get.to(() => const ViewAllUsersScreen());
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTimeFilterButtons(),
            SizedBox(height: 24.h),
            _buildActiveUsersSection(),
            SizedBox(height: 24.h),
            _buildAnalyticsSection(),
            SizedBox(height: 24.h),
            _buildSubscribedUsersSection(),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(
        'User Statics',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 20.sp,
          color: Colors.black, // Ensuring title is visible
        ),
      ),
      elevation: 0,
      backgroundColor: Colors.white, // Changed from transparent to white
    );
  }

  Widget _buildTimeFilterButtons() {
    const filters = ['1 week', '30 days', '60 days', '90 days', '120 days'];
    return SizedBox(
      height: 36.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = _selectedTimeFilter == filter;
          return ChoiceChip(
            label: Text(filter),
            selected: isSelected,
            onSelected: (selected) {
              if (selected) {
                setState(() {
                  _selectedTimeFilter = filter;
                  _fetchUsersAndStats(); // Re-fetch or filter data based on the new time selection
                });
              }
            },
            selectedColor:
                AppColors.primaryButtonColor, // Use your app's primary color
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black54,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            backgroundColor: Colors.grey[200],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.r),
              side: BorderSide(
                color: isSelected
                    ? AppColors.primaryButtonColor
                    : Colors.grey[300]!,
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          );
        },
      ),
    );
  }

  Widget _buildSectionCard(
      {required String title, required Widget child, Widget? trailing}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
              if (trailing != null) trailing,
            ],
          ),
          SizedBox(height: 16.h),
          child,
        ],
      ),
    );
  }

  Widget _buildActiveUsersSection() {
    List<String> xAxisData = _activeUsersWeekly.keys.toList();
    List<num> seriesData =
        xAxisData.map((key) => _activeUsersWeekly[key] ?? 0).toList();

    String echartOption = '''
    {
      "grid": {
        "left": "3%",
        "right": "4%",
        "bottom": "3%",
        "containLabel": true
      },
      "xAxis": {
        "type": "category",
        "data": ${jsonEncode(xAxisData)},
        "axisTick": {
          "alignWithLabel": true
        },
        "axisLabel": {
          "fontSize": 10
        }
      },
      "yAxis": {
        "type": "value",
        // "axisLabel": {
        //   "formatter": "(value) => { if (value >= 1000) { return (value / 1000) + \'k\'; } return value.toString(); }"
        // }
      },
      "series": [{
        "name": "Active Users",
        "data": ${jsonEncode(seriesData)},
        "type": "bar",
        "barWidth": "40%",
        "itemStyle": {
          "color": "#4A5D9E",
          "borderRadius": [5, 5, 0, 0]
        }
      }]
    }
    ''';

    return _buildSectionCard(
      title: 'Active Users',
      // trailing: IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
      child: Container(
        height: 250.h,
        width: 1.sw,
        padding: EdgeInsets.all(10.r),
        child: Echarts(
          key: ValueKey(_selectedTimeFilter +
              _users.length.toString()), // Ensure rebuild on data change
          option: echartOption,
        ),
      ),
    );
  }

  Widget _buildAnalyticsSection() {
    return _buildSectionCard(
      title: 'Analytics',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAnalyticsCard('$_totalUsers', 'Total Users',
                  Colors.green.withOpacity(0.1), Colors.green),
              _buildAnalyticsCard('$_totalMonthly', 'Monthly Subs',
                  Colors.blue.withOpacity(0.1), Colors.blue),
            ],
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildAnalyticsCard('$_totalAnnual', 'Annual Subs',
                  Colors.orange.withOpacity(0.1), Colors.orange),
              _buildAnalyticsCard('$_totalNotSubscribed', 'Not Subscribed',
                  Colors.grey.withOpacity(0.1), Colors.grey),
            ],
          ),
          SizedBox(height: 20.h),
          Container(
            height: 180.h,
            alignment: Alignment.center,
            child: _totalUsers > 0
                ? PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40.r,
                      sections: [
                        PieChartSectionData(
                          color: AppColors.pieChartGreen,
                          value: _monthlyPercentage,
                          title: '${_monthlyPercentage.toStringAsFixed(0)}%',
                          radius: 50.r,
                          titleStyle: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        PieChartSectionData(
                          color: AppColors.pieChartOrange,
                          value: _annualPercentage,
                          title: '${_annualPercentage.toStringAsFixed(0)}%',
                          radius: 50.r,
                          titleStyle: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                        PieChartSectionData(
                          color: Colors.grey,
                          value: _notSubscribedPercentage,
                          title:
                              '${_notSubscribedPercentage.toStringAsFixed(0)}%',
                          radius: 50.r,
                          titleStyle: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ],
                    ),
                  )
                : const Text("No user data for chart"),
          ),
          // TODO: Add legend for Pie Chart if needed, similar to the reference image
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard(
      String value, String label, Color bgColor, Color textColor) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: textColor),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style:
                  TextStyle(fontSize: 10.sp, color: textColor.withOpacity(0.8)),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubscribedUsersSection() {
    final monthlyUsers =
        _users.where((u) => u.subscriptionType == 'months').toList();
    final annualUsers =
        _users.where((u) => u.subscriptionType == 'years').toList();
    final allSubscribed = [...monthlyUsers, ...annualUsers];

    if (allSubscribed.isEmpty) {
      return _buildSectionCard(
        title: 'Subscribed Users',
        child: const Center(child: Text('No subscribed users found.')),
      );
    }

    return _buildSectionCard(
      title: 'Subscribed Users (${allSubscribed.length})',
      child: Column(
        children: [
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allSubscribed.length > 3 ? 3 : allSubscribed.length,
            itemBuilder: (context, index) {
              final user = allSubscribed[index];
              String type =
                  user.subscriptionType == 'years' ? 'Annual' : 'Monthly';
              String subscriptionType = user.subscriptionType.isNotEmpty
                  ? user.subscriptionType
                  : type;

              log('subscriptionType: $subscriptionType');

              return _buildSubscribedUserTile(
                  user.name, subscriptionType, user.userAvatar);
            },
            separatorBuilder: (context, index) =>
                Divider(height: 1.h, color: Colors.grey[300]),
          ),
          if (allSubscribed.length > 3) ...[
            SizedBox(height: 8.h),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Get.to(() => const ViewAllUsersScreen());
                },
                child: const Text('View All'),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildSubscribedUserTile(
      String name, String subscriptionType, String avatarUrl) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: NetworkImage(avatarUrl), // Placeholder
      ),
      title: Text(name, style: TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subscriptionType),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        // TODO: Navigate to user detail or subscription detail
      },
    );
  }
}
