import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:swappin_numbers/auditorium/auditorium_home.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/controller/ocr_controller.dart';
import 'package:swappin_numbers/dean_office/view/credit_report.dart';
import 'package:swappin_numbers/frat_houuse/controller/frat_house_controller.dart';
import 'package:url_launcher/url_launcher.dart';

import '../profile/controller/profile_controller.dart';
import '../stripe/view/subscription_screen.dart';

class DeanOfficeNoActivity extends StatefulWidget {
  const DeanOfficeNoActivity({super.key});

  @override
  State<DeanOfficeNoActivity> createState() => _DeanOfficeNoActivityState();
}

class _DeanOfficeNoActivityState extends State<DeanOfficeNoActivity> {
  bool isLoading = false;
  final PostsContoller _postsContoller = Get.find<PostsContoller>();
  final OCRController _ocrController = Get.find<OCRController>();

  void _showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 16.h),
                Padding(
                  padding: EdgeInsets.all(20.0.r),
                  child: Text(
                    "You have not purchased any Subscription!!!",
                    style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.neutralText,
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: 32.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: CupertinoButton(
                    color: AppColors.primaryButtonColor,
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const MembershipScreen(),
                        ),
                      );
                    },
                    child: Text(
                      'Subscribe Now!',
                      style: TextStyle(fontSize: 16.sp, color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close the dialog
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryButtonColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      'Go Back',
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: AppColors.primaryButtonColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    // TODO: implement initState
   isLoading= _ocrController.isLoading.value ?? false;
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    _postsContoller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const String googleUrl = "https://www.smartcredit.com/?PID=38584";
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload PDF'),
      ),
      body: isLoading
          ? Center(
              child: CustomLoadingIndicator(size: 25.w),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search,
                      size: 100,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'No recent activity here',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Signup to Smart Credit to see your report',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'OR',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Upload PDF',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 40),
                    Container(
                      // decoration: ,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_postsContoller.currentUser.value!.isSubscribed &
                              _postsContoller
                                  .currentUser.value!.isSubscribedWithCourses) {
                            if (await canLaunchUrl(Uri.parse(googleUrl))) {
                              await launchUrl(Uri.parse(googleUrl),
                                  mode: LaunchMode.externalApplication);
                            } else {
                              throw 'Could not launch $googleUrl';
                            }
                          } else {
                            _showConfirmationDialog();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButtonColor,
                          minimumSize: Size(double.infinity, 50.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0.r),
                          ),
                        ),
                        child: Text(
                          'Generate Now',
                          style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    Container(
                      // decoration: ,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_postsContoller.currentUser.value!.isSubscribed &
                              _postsContoller
                                  .currentUser.value!.isSubscribedWithCourses) {
                            
                            // Set loading state
                            setState(() {
                              isLoading = true;
                            });
                            _ocrController.isLoading.value = true;
                            
                            try {
                              // Process the PDF
                              bool success = await OCRController().pickAndProcessPdf();
                              
                              // Reset loading state
                              setState(() {
                                isLoading = false;
                              });
                              _ocrController.isLoading.value = false;
                              
                              // Load the data from shared preferences
                              await AppData.shared.loadFromSharedPreferences();
                              
                              if (success) {
                                // Navigate to CustomNavBar only if successful
                                Future.delayed(const Duration(milliseconds: 500), () {
                                  Get.offAll(() => const CustomNavBar());
                                });
                              } else {
                                // Show a message if the process failed or was canceled
                                Get.snackbar(
                                  'Processing Failed',
                                  'PDF processing was canceled or no data could be extracted.',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor: Colors.red[400],
                                  colorText: Colors.white,
                                  duration: const Duration(seconds: 3),
                                );
                              }
                            } catch (e) {
                              // Reset loading state
                              setState(() {
                                isLoading = false;
                              });
                              
                              // Show error message
                              Get.snackbar(
                                'Error',
                                'An error occurred while processing the PDF: ${e.toString()}',
                                snackPosition: SnackPosition.TOP,
                                backgroundColor: Colors.red,
                                colorText: Colors.white,
                              );
                              print('OCR Error: $e');
                            }
                          } else {
                            _showConfirmationDialog();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButtonColor,
                          minimumSize: Size(double.infinity, 50.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0.r),
                          ),
                        ),
                        child: Text(
                          'Upload PDF',
                          style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: Colors.white),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
    );
  }
}
