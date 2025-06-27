import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_echarts/flutter_echarts.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swappin_numbers/common/user_activity_service.dart';
import 'dart:convert';

import '../../onboarding_screens/on_boarding.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Map<String, int> _activeUsersData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActiveUsersData();
  }

  Future<void> _loadActiveUsersData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get active users data for the past 7 days
      final activeUsersData = await UserActivityService.getActiveUsersForTimeRange(7);
      setState(() {
        _activeUsersData = activeUsersData;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading active users data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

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
        scrolledUnderElevation: 0,
        title: const Text('Statics', style: TextStyle(color: Colors.black)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadActiveUsersData,
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.black),
            onPressed: () {},
          ),
          const CircleAvatar(
            backgroundColor: Colors.grey,
            child: Icon(Icons.person, color: Colors.white),
          ),
          SizedBox(width: 12.w),
        ],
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
              leading: const Icon(Icons.stacked_line_chart),
              title: const Text('Stats'),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.upload),
              title: const Text('Upload'),
              onTap: () {},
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
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 16.h),
              _buildBarChartCard(),
              SizedBox(height: 16.h),
              _buildAnalyticsCard(),
              SizedBox(height: 26.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeButton(String text, bool isSelected) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.0.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryButtonColor : Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.grey),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildBarChartCard() {
    if (_isLoading) {
      return Card(
        color: Colors.white,
        elevation: 5,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        child: Container(
          height: 300.h,
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    List<String> xAxisData = _activeUsersData.keys.toList();
    List<num> seriesData = xAxisData.map((key) => _activeUsersData[key] ?? 0).toList();

    // If no data, show placeholder
    if (xAxisData.isEmpty) {
      xAxisData = ['No Data'];
      seriesData = [0];
    }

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
        }
      },
      "yAxis": {
        "type": "value"
      },
      "series": [{
        "data": ${jsonEncode(seriesData)},
        "type": "bar",
        "itemStyle": {
          "color": "#425D9F"
        }
      }]
    }
    ''';

    return Card(
      color: Colors.white,
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Active Users',
                  style:
                      TextStyle(fontWeight: FontWeight.w500, fontSize: 17.sp)),
            ),
            SizedBox(height: 16.h),
            Container(
              height: 250.h,
              width: 1.sw,
              padding: EdgeInsets.all(10.r),
              child: Echarts(
                option: echartOption,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsCard() {
    return Card(
      color: Colors.white,
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Analytics',
                  style:
                      TextStyle(fontWeight: FontWeight.w500, fontSize: 17.sp)),
            ),
            SizedBox(
              height: 10.h,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildAnalyticsItem('45674', 'Active Users', const Color(0xFF15B097),
                    const Color(0xFFA4F4E7)),
                _buildAnalyticsItem(
                    '345', 'Courses Purchased', Colors.blue, const Color(0xFFA7E3FF)),
                _buildAnalyticsItem(
                    '56', 'Videos Purchased', Colors.orange, const Color(0xFFFFD396)),
                _buildAnalyticsItem(
                    '\$1,567', 'Income', const Color(0xFFEDA145), const Color(0xFFFFEB9A)),
              ],
            ),
            SizedBox(height: 16.h),
            _buildDonutChart(),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10.w,
                      height: 10.h,
                      decoration: BoxDecoration(
                          color: AppColors.pieChartGreen,
                          borderRadius: BorderRadius.circular(2.r)),
                    ),
                    SizedBox(
                      width: 5.w,
                    ),
                    Text(
                      '0-10',
                      style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.neutralText),
                    ),
                  ],
                ),
                // SizedBox(width: 40.w,),
                Row(
                  children: [
                    Container(
                      width: 10.w,
                      height: 10.h,
                      decoration: BoxDecoration(
                          color: AppColors.pieChartOrange,
                          borderRadius: BorderRadius.circular(2.r)),
                    ),
                    SizedBox(
                      width: 5.w,
                    ),
                    Text(
                      '10-20',
                      style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.neutralText),
                    ),
                  ],
                ),
                // SizedBox(width: 40.w,),
                Row(
                  children: [
                    Container(
                      width: 10.w,
                      height: 10.h,
                      decoration: BoxDecoration(
                          color: AppColors.pieChartPink,
                          borderRadius: BorderRadius.circular(2.r)),
                    ),
                    SizedBox(
                      width: 5.w,
                    ),
                    Text(
                      '30-40',
                      style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.neutralText),
                    ),
                  ],
                ),
                // SizedBox(width: 40.w,),
                Row(
                  children: [
                    Container(
                      width: 10.w,
                      height: 10.h,
                      decoration: BoxDecoration(
                          color: AppColors.pieChartBlue,
                          borderRadius: BorderRadius.circular(2.r)),
                    ),
                    SizedBox(
                      width: 5.w,
                    ),
                    Text(
                      '40-50',
                      style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.neutralText),
                    ),
                  ],
                ),
                // SizedBox(width: 10.w,),
              ],
            ),
            SizedBox(
              height: 5.h,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // SizedBox(height: 10.h,),
                Text(
                  '40%',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    // color: AppColors.neutralText
                  ),
                ),
                Text(
                  '60%',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    // color: AppColors.neutralText
                  ),
                ),
                Text(
                  '70%',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    // color: AppColors.neutralText
                  ),
                ),
                Text(
                  '80%',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    // color: AppColors.neutralText
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsItem(
      String value, String label, Color color, Color boxColor) {
    return Container(
      padding: EdgeInsets.all(5.r),
      decoration: BoxDecoration(
          color: boxColor,
          border: Border.all(width: 0.5.w, color: boxColor),
          borderRadius: BorderRadius.circular(12.r)),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
                fontSize: 16.sp, fontWeight: FontWeight.bold, color: color),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 8.sp, color: const Color(0xFF898384)),
          ),
        ],
      ),
    );
  }

  Widget _buildDonutChart() {
    return SizedBox(
      height: 0.2.sh,
      // width: 1.sw,
      child: PieChart(
        PieChartData(
          sections: [
            PieChartSectionData(
              color: AppColors.pieChartOrange,
              value: 40,
              title: '40%',
              radius: 40.w,
              titleStyle: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            PieChartSectionData(
              color: AppColors.pieChartGreen,
              value: 30,
              title: '30%',
              radius: 35.w,
              titleStyle: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            PieChartSectionData(
              color: AppColors.pieChartBlue,
              value: 20,
              title: '20%',
              radius: 30.w,
              titleStyle: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            PieChartSectionData(
              color: AppColors.pieChartPink,
              value: 10,
              title: '10%',
              radius: 25.w,
              titleStyle: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
          ],
          sectionsSpace: 0,
          centerSpaceRadius: 30.r,
        ),
      ),
    );
  }
}
