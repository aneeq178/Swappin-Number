import 'dart:developer';
import 'dart:math';

import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/dean_office/view/further_credit_report.dart';
import 'package:swappin_numbers/dean_office/view/line_chart.dart';

import '../../constants/colors.dart';

class CreditReportScreen extends StatefulWidget {
  const CreditReportScreen({super.key});

  @override
  _CreditReportScreenState createState() => _CreditReportScreenState();
}

class _CreditReportScreenState extends State<CreditReportScreen> {
  bool showMonthly = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: Text(
          'Credit Report',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
                                
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 30.h),

              // Circular Progress Ring for Credit Score
              Center(
                child: CircularPercentIndicator(
                  radius: 120.w,
                  lineWidth: 15.w,
                  percent: 0.7, // 70% of the progress
                  circularStrokeCap: CircularStrokeCap.round,
                  backgroundColor: Colors.grey.shade200,
                  progressColor: Colors.redAccent,
                  center: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('600',
                          style: TextStyle(
                              fontSize: 28.sp, fontWeight: FontWeight.w700)),
                      Text(
                          'Updated on ${AppData.shared.date}\nPostGrid Score Analytics',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 14.sp, color: const Color(0xFF898384))),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 40.h),

              // Toggle between Weekly and Monthly data
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => setState(() {
                      showMonthly = false;
                    }),
                    child: Text('Week',
                        style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: !showMonthly
                                ? const Color(0xFFF36621)
                                : Colors.black)),
                  ),
                  SizedBox(width: 20.w),
                  GestureDetector(
                    onTap: () => setState(() {
                      showMonthly = true;
                    }),
                    child: Text('Month',
                        style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: showMonthly
                                ? const Color(0xFFF36621)
                                : Colors.black)),
                  ),
                ],
              ),
              SizedBox(
                height: 5.h,
              ),
              // Line Chart
              SizedBox(
                height: 220.h,
                width: 1.sw,
                // child: LineChart(
                //   LineChartData(
                //     gridData: FlGridData(show: false),
                //     titlesData: FlTitlesData(
                //       bottomTitles:
                //           AxisTitles(sideTitles: _buildBottomTitles()),
                //       leftTitles:
                //           AxisTitles(sideTitles: SideTitles(showTitles: false)),
                //       rightTitles:
                //           AxisTitles(sideTitles: SideTitles(showTitles: false)),
                //           topTitles:  AxisTitles(sideTitles: SideTitles(showTitles: false)),
                //     ),
                //     borderData: FlBorderData(show: false),
                //     lineBarsData: [
                //       LineChartBarData(
                //         isCurved: true,
                //         spots: showMonthly
                //             ? _getMonthlySpots()
                //             : _getWeeklySpots(),
                //         color:  Colors.blue,
                //         barWidth: 4,
                //         dotData: FlDotData(show: true),
                //       ),
                //     ],
                //   ),
                // ),
                child: LineChartSample(
                  isShowingMonthly: showMonthly,
                ),
              ),

              SizedBox(height: 20.h),

              // Recent Events
              Card(
                elevation: 3,
                color: Colors.white,
                child: ListTile(
                  leading: CircleAvatar(
                      radius: 20.r,
                      backgroundColor: const Color(0xFFEEEEEE),
                      child: Image.asset(
                        'assets/images/space_ship.png',
                        fit: BoxFit.contain,
                        width: 19.w,
                        height: 19.h,
                      )),
                  title: Text(
                    'Great Job You have earned 70 points since joining swappen number Academy',
                    style:
                        TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
                  ),
                  // subtitle: Text('June - July 2024'),
                ),
              ),
              SizedBox(height: 20.h),

              // Action Section
              Text('Recent Events',
                  style:
                      TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w700)),
              Text('Your recent events since joining swappen number Academy',
                  style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF898384))),
              Card(
                color: Colors.white,
                child: ListTile(
                  title: Row(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 10.0.r),
                        child: const Icon(Icons.calendar_month_outlined),
                      ),
                      Padding(
                        padding: EdgeInsets.all(10.0.r),
                        child: const Text('June - Jul 2024'),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    'You have joined Swappen number Academy and created your account',
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF898384)),
                  ),
                  trailing: SizedBox(
                    width: 100.w,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          Icons.arrow_upward,
                          color: const Color(0xFFF36621),
                          size: 25.r,
                        ),
                        Text(
                          '50 Points',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFFF36621),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // Action Section
              Text('Action',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                  )),
              Card(
                color: Colors.white,
                child: ListTile(
                  leading: CircleAvatar(
                      radius: 20.r,
                      backgroundColor: const Color(0xFFEEEEEE),
                      child: Image.asset(
                        'assets/images/error.png',
                        fit: BoxFit.contain,
                        width: 39.w,
                        height: 39.h,
                      )),
                  title: Text('Dispute Error',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w700,
                      )),
                  subtitle: Text(
                    'Dispute an error in your report that is hurting your score',
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF898384)),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios),
                ),
              ),

              SizedBox(height: 20.h),
              SizedBox(
                width: double.infinity,
                height: 44.h,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => FurtherCreditReport(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButtonColor,
                    // padding: EdgeInsets.symmetric(vertical: 1.0.r),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                    ),
                  ),
                  child: Text(
                    "Next",
                    style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  // Monthly data points
  List<FlSpot> _getMonthlySpots() {
    return [
      const FlSpot(0, 1.2),
      const FlSpot(1, 1.5),
      const FlSpot(2, 1.7),
      const FlSpot(3, 1.8),
      const FlSpot(4, 2.2),
      const FlSpot(5, 2.5),
    ];
  }

  // Weekly data points
  List<FlSpot> _getWeeklySpots() {
    return [
      const FlSpot(0, 0.8),
      const FlSpot(1, 1.3),
      const FlSpot(2, 1.5),
      const FlSpot(3, 1.7),
      const FlSpot(4, 2),
      const FlSpot(5, 2.2),
    ];
  }

  // Bottom titles for the graph
  SideTitles _buildBottomTitles() {
    return SideTitles(
      showTitles: true,
      interval: 1,
      getTitlesWidget: (value, meta) {
        const months = ['June', 'July', 'Aug', 'Sep', 'Oct', 'Nov'];
        return Text(months[value.toInt()],
            style: const TextStyle(color: Colors.black));
      },
    );
  }
}
