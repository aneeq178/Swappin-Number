import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/view/write_dispute.dart';
import 'package:swappin_numbers/dean_office/view/user_disputes_screen.dart';

class FurtherCreditReport extends StatefulWidget {
  const FurtherCreditReport({super.key});

  @override
  State<FurtherCreditReport> createState() => _FurtherCreditReportState();
}

class _FurtherCreditReportState extends State<FurtherCreditReport>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: 
      Text(
                                'Credit Report',
                                style: TextStyle(
                                  color: AppColors.primaryButtonColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.sp,
                                )),
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        elevation: 0,
        // leading: GestureDetector(
        //   onTap: (){
        //     Navigator.pop(context);
        //   },
        //   child: Icon(Icons.arrow_back_ios, color: Colors.black)),
        // actions: [
        //   Icon(Icons.more_vert, color: Colors.black),
        // ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(50.h),
          child: TabBar(
            dividerHeight: 0,
            controller: _tabController,
            indicatorColor: Colors.blue,
            indicatorWeight: 3.0.h,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            labelStyle: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
            unselectedLabelStyle: TextStyle(
              color: Colors.black,
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
            ),
            tabs: const [
              Tab(text: 'Experian'),
              Tab(text: 'Equifax'),
              Tab(text: 'Transunion'),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.h),

            SizedBox(height: 24.h),

            SizedBox(
              height: 300.h,
              child: TabBarView(
                controller: _tabController,
                children: [
                  Center(
                    child: CircularPercentIndicator(
                      radius: 120.w,
                      lineWidth: 15.w,
                      percent: 0.7,
                      circularStrokeCap: CircularStrokeCap.round,
                      backgroundColor: Colors.grey.shade200,
                      progressColor: Colors.redAccent,
                      center: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${AppData.shared.transunionScore}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 28.sp,
                                  fontWeight: FontWeight.w700)),
                          Text(
                              'Updated on ${AppData.shared.date}\nPostGrid Score Analytics',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 14.sp,
                                  color: const Color(0xFF898384))),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: CircularPercentIndicator(
                      radius: 120.w,
                      lineWidth: 15.w,
                      percent: 0.7,
                      circularStrokeCap: CircularStrokeCap.round,
                      backgroundColor: Colors.grey.shade200,
                      progressColor: Colors.redAccent,
                      center: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${AppData.shared.experianScore}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 28.sp,
                                  fontWeight: FontWeight.w700)),
                          Text(
                              'Updated on ${AppData.shared.date}\nPostGrid Score Analytics',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 14.sp,
                                  color: const Color(0xFF898384))),
                        ],
                      ),
                    ),
                  ),
                  Center(
                    child: CircularPercentIndicator(
                      radius: 120.w,
                      lineWidth: 15.w,
                      percent: 0.7,
                      circularStrokeCap: CircularStrokeCap.round,
                      backgroundColor: Colors.grey.shade200,
                      progressColor: Colors.redAccent,
                      center: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${AppData.shared.equifaxScore}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 28.sp,
                                  fontWeight: FontWeight.w700)),
                          Text(
                              'Updated on ${AppData.shared.date}\nPostGrid Score Analytics',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 14.sp,
                                  color: const Color(0xFF898384))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24.h),

            // Great Job Card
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
            SizedBox(height: 16.h),

            // Factors effecting your credit
            SizedBox(
              width: 1.sw,
              // height: 0.1.sh,

              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.lightbulb_outline,
                        color: Colors.orange),
                  ),
                  SizedBox(width: 12.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Factors effecting Your Credit',
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4.h),
                      SizedBox(
                        width: 0.7.sw,
                        child: Text(
                          'Check the top factor impacting your credit report score',
                          style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                        ),
                      ),
                      SizedBox(
                        height: 10.h,
                      ),
                      Container(
                        padding: EdgeInsets.all(5.r),
                        decoration: BoxDecoration(
                            border: Border.all(
                              width: 0.5.w,
                              color: Colors.grey,
                            ),
                            borderRadius: BorderRadius.circular(8.r)),
                        child: Row(
                          children: [
                            Text(
                              'View factors',
                              style: TextStyle(
                                fontSize: 12.sp,
                              ),
                            ),
                            Icon(
                              Icons.arrow_outward_outlined,
                              weight: 0.5.w,
                              size: 20.r,
                              color: Colors.grey,
                            )
                          ],
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // Problems in Accounts Section
            Container(
              height: 0.32.sh,
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(width: 0.5.w, color: Colors.grey),
                borderRadius: BorderRadius.circular(12.r),
                // boxShadow: [
                //   BoxShadow(color: Colors.grey.shade200, blurRadius: 8.r),
                // ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Problems In Accounts',
                      style: TextStyle(
                          fontSize: 16.sp, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Wanna Check which of your accounting is holding you backin building your credit Uniformly?',
                      style: TextStyle(
                          fontSize: 14.sp, color: AppColors.neutralText),
                    ),
                    SizedBox(
                      height: 15.h,
                    ),
                    SizedBox(
                      width: 1.sw,
                      child: Divider(
                        thickness: 1.w,
                        color: Colors.grey,
                      ),
                    ),
                    // Account Problems
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Bank of America',
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text(
                        'Loose Payment with high utilization',
                        style: TextStyle(color: AppColors.neutralText),
                      ),
                      trailing: Icon(Icons.arrow_forward_ios,
                          size: 16.sp, color: AppColors.neutralText),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Capital one bank USA',
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text(
                        'Missed payments',
                        style: TextStyle(color: AppColors.neutralText),
                      ),
                      trailing: Icon(Icons.arrow_forward_ios,
                          size: 16.sp, color: AppColors.neutralText),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // Write Dispute Letter Button
            Container(
              width: 0.5.sw,
              decoration: BoxDecoration(
                  gradient: AppColors.primaryButtonGradient,
                  borderRadius: BorderRadius.circular(100.r)),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) {
                      return DisputeDetailsScreen();
                    },
                  ));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.withOpacity(0),
                  elevation: 0,
                  padding:
                      EdgeInsets.symmetric(horizontal: 15.w, vertical: 0.h),
                ),
                child: Row(
                  children: [
                    Text('Write Dispute Letter',
                        style: TextStyle(fontSize: 12.sp, color: Colors.white)),
                    SizedBox(
                      width: 10.w,
                    ),
                    CircleAvatar(
                        radius: 10.r,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.arrow_outward_rounded,
                          size: 15.r,
                        ))
                  ],
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // // Add a new button for viewing disputes
            // Container(
            //   width: 0.5.sw,
            //   decoration: BoxDecoration(
            //       gradient: AppColors.primaryButtonGradient,
            //       borderRadius: BorderRadius.circular(100.r)),
            //   child: ElevatedButton(
            //     onPressed: () {
            //       Navigator.of(context).push(MaterialPageRoute(
            //         builder: (context) {
            //           return UserDisputesScreen();
            //         },
            //       ));
            //     },
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor: Colors.red.withOpacity(0),
            //       elevation: 0,
            //       padding:
            //           EdgeInsets.symmetric(horizontal: 15.w, vertical: 0.h),
            //     ),
            //     child: Row(
            //       children: [
            //         Text('My Disputes',
            //             style: TextStyle(fontSize: 12.sp, color: Colors.white)),
            //         SizedBox(
            //           width: 10.w,
            //         ),
            //         CircleAvatar(
            //             radius: 10.r,
            //             backgroundColor: Colors.white,
            //             child: Icon(
            //               Icons.format_list_bulleted,
            //               size: 15.r,
            //             ))
            //       ],
            //     ),
            //   ),
            // ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }
}
