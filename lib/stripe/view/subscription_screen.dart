import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/stripe/view/add_new_card_screen.dart';
import 'package:swappin_numbers/stripe/view/create_subscription.dart';
import 'package:swappin_numbers/stripe/view/payment_method_screen.dart';

class MembershipScreen extends StatefulWidget {
  const MembershipScreen({super.key});

  @override
  _MembershipScreenState createState() => _MembershipScreenState();
}

class _MembershipScreenState extends State<MembershipScreen> {
  bool isAllInclusive = true; // Toggle between monthly and annual payment

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    Text(
                      "Swappin Numbers Academy",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 28.sp,
                      ),
                    ),
                    Text(
                      "Build Your Credit Fast",
                      style: TextStyle(
                          fontSize: 12.sp, color: AppColors.neutralText),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isAllInclusive = true;
                      });
                    },
                    child: Column(
                      children: [
                        Text(
                          "All-Inclusive Package",
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color:
                                isAllInclusive ? Colors.orange : Colors.black,
                          ),
                        ),
                        if (isAllInclusive)
                          Container(
                            width: 150.w,
                            height: 2.h,
                            color: Colors.orange,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              isAllInclusive ? buildAllInclusivePackage() : Container(),
              SizedBox(height: 40.h),
              SizedBox(
                height: 48.h,
                width: 1.sw,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryButtonColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onPressed: () {
                    showPlanSelectionDialog();
                  },
                  child: Text(
                    "Choose Plan",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildAllInclusivePackage() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10.r,
            spreadRadius: 2.r,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "All-Inclusive Package",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18.sp),
          ),
          SizedBox(height: 10.h),
          Text(
            "Included Services:",
            style: TextStyle(fontSize: 14.sp),
          ),
          SizedBox(height: 10.h),
          buildServiceItem("Courses & Ebooks",
              "Learn how to dispute negative items legally, understand Metro 2 and FCRA regulations, and how to structure a six-figure credit or funding business from the ground up. You'll get access to step-by-step courses, templates, and downloadable resources."),
          buildServiceItem("Al-Powered Dispute System",
              "Our platform walks you through the entire credit repair process. Just upload your credit reports, select the accounts you want to dispute, and the app will auto generate legally formatted dispute letters - backed by Metro 2 codes, FCRA laws, and court cases."),
          buildServiceItem("Smart Uploads & Tracking",
              "Upload your credit reports, mark inaccurate or negative accounts, and track the entire dispute process through your dashboard. USPS tracking and dispute history are included."),
          buildServiceItem("FratHouse Community",
              "This is a private space where members post their results, ask questions, network, and share success strategies. It's support, accountability, and momentum all in one."),
          buildServiceItem("Referral Program",
              "Earn cash by referring others. You'll get your own referral dashboard where you can track invites, payouts, and your place on the leaderboard. Simple, transparent, and fully automated."),
          SizedBox(height: 20.h),
          Text(
            "Monthly Payment: \$97.00 (sign-up fee waived)",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
          ),
          SizedBox(height: 10.h),
          Text(
            "Annual Payment: \$870",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }

  Widget buildServiceItem(String title, String description) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check, color: Colors.black, size: 20.r),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 12.sp),
                ),
                Text(
                  description,
                  style: TextStyle(fontSize: 10.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void showPlanSelectionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            "Select Payment Plan",
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(
                  "Monthly Payment: \$97.00",
                  style: TextStyle(fontSize: 14.sp),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Get.to(const AddNewCardPage(
                    Ebook: false,
                    amount: 97,
                    annual: false,
                    annualWithCourses: false,
                    occurrences: 11,
                  ));
                  // navigateToPaymentScreen("Monthly Payment: \$89.99");
                },
              ),
              ListTile(
                title: Text(
                  "Annual Payment Including Courses: \$870",
                  style: TextStyle(fontSize: 14.sp),
                ),
                onTap: () {
                  Navigator.pop(context);
                  Get.to(const AddNewCardPage(
                    Ebook: false,
                    amount: 870,
                    annual: true,
                    annualWithCourses: true,
                    occurrences: 10,
                  ));
                  // navigateToPaymentScreen("Annual Payment: \$997");
                },
              ),
            ],
          ),
        );
      },
    );
  }

//   void navigateToPaymentScreen(String plan) {
//     Navigator.of(context).push(MaterialPageRoute(
//       builder: (context) => AddNewCardPage(amount: amount),
//     ));
//   }
}
