import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swappin_numbers/auth/view/signup.dart';
import 'package:swappin_numbers/common/nav_bar.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  _AnalyticsScreenState createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool isWeekSelected = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        scrolledUnderElevation: 0, 
        backgroundColor: Colors.white,
        title: const Text('Analytics'),
        leading: IconButton(
          icon: const Icon(Icons.cancel_outlined),
          onPressed: () {
            Navigator.pushReplacement(context, MaterialPageRoute(builder:(context) => const CustomNavBar(),));
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_on_outlined),
            onPressed: () {},
          ),
          Padding(
            padding: EdgeInsets.all(8.0.r),
            child: const CircleAvatar(
              backgroundImage: NetworkImage('https://via.placeholder.com/150'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Course content Purchasing Reporting',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 36.h),
              Text(
                'Weekly University Coaching Course',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Los Angelus, CV 099910',
                style: TextStyle(
                  fontSize: 16.sp,
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Text(
                    'Reporting Status: ',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(
                    width: 50.w,
                  ),
                  Container(
                    width: 80.w,
                    height: 30.h,
                    decoration: BoxDecoration(
                        color: const Color(0xFFA4F4E7),
                        borderRadius: BorderRadius.circular(50.r)),
                    child: Center(
                        child: Text(
                      'Active',
                      style: TextStyle(fontSize: 12.sp),
                    )),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () => setState(() {
                      isWeekSelected = false;
                    }),
                    child: Text('Week',
                        style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: !isWeekSelected
                                ? const Color(0xFFF36621)
                                : Colors.black)),
                  ),
                  SizedBox(width: 40.w),
                  GestureDetector(
                    onTap: () => setState(() {
                      isWeekSelected = true;
                    }),
                    child: Text('Month',
                        style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: isWeekSelected
                                ? const Color(0xFFF36621)
                                : Colors.black)),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Center(
                child: Column(
                  children: [
                    SizedBox(
                      width: 1.sw,
                      height: 0.25.sh,
                      child: PieChart(
                        PieChartData(
                          sections: [
                            PieChartSectionData(
                              color: const Color(0xFFE4626F),
                              value: 40,
                              title: '',
                            ),
                            PieChartSectionData(
                              color: const Color(0xFF15B097),
                              value: 30,
                              title: '',
                            ),
                            PieChartSectionData(
                              color: const Color(0xFF425D9F),
                              value: 30,
                              title: '',
                            ),
                            PieChartSectionData(
                              color: const Color(0xFFF36621),
                              value: 10,
                              title: '',
                            ),
                          ],
                          centerSpaceRadius: 70.r,
                        ),
                      ),
                    ),
                    SizedBox(height: 30.h),
                  Row(
                    
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Legend(
                        color: Color(0xFF425D9F),
                        title: "TextBook",
                      ),
                  SizedBox(width: 8.w),
                  
                      const Legend(
                        color: Color(0xFFF36621),
                        title: "e learning modules",
                      ),
                  SizedBox(width: 8.w),
                  
                     const  Legend(
                        color: Color(0xFFE4626F),
                        title: "Videos",
                      ),
                  SizedBox(width: 8.w),
                  
                  
                    ],
                  ),
                    SizedBox(height: 8.h),
                  
                     const  Legend(
                        color: Color(0xFF15B097),
                        title: "Software licenses",
                      ),
                  // SizedBox(width: 8.w),
                    SizedBox(height: 8.h),
                    Center(
                      child: Text(
                        '5678 Points',
                        style: TextStyle(
                            fontSize: 24.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Transactions',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(
                width: 1.sw,
                height:205.h ,
                child: Card(
                  elevation: 10,
                  color: Colors.white,
                  child: ListView(
                    children: const [
                      TransactionTile(
                        label: 'E learning module',
                        date: '5 Feb',
                        points: -45,
                        color: Color(0xFFE4626F),
                      ),
                      TransactionTile(
                        label: 'Text Book',
                        date: '5 Feb',
                        points: -65,
                        color: Color(0xFF15B097),
                      ),
                      TransactionTile(
                        label: 'Software Licence',
                        date: '5 Feb',
                        points: -87,
                        color: Color(0xFF425D9F),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TransactionTile extends StatelessWidget {
  final String label;
  final String date;
  final int points;
  final Color color;

  const TransactionTile({super.key, 
    required this.label,
    required this.date,
    required this.points,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color,
        child: Text(label.substring(0, 2)),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        date,
        style: TextStyle(
          fontSize: 10.sp,
        ),
      ),
      trailing: Text(
        '$points Points',
        style: TextStyle(
          color: points < 0 ? const Color(0xFFE4626F) : const Color(0xFF15B097),
          fontWeight: FontWeight.bold,
          fontSize: 18.sp,
        ),
      ),
    );
  }
}

class Legend extends StatelessWidget {
  final Color color;
  final String title;
  const Legend({super.key, required this.color, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color,
          radius: 5.r,
        ),
        SizedBox(width: 10.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w400,
          ),
        )
      ],
    );
  }
}
