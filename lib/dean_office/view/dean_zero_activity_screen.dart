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

import 'package:swappin_numbers/ai_buddy/controller/chat_controller.dart';
import 'package:swappin_numbers/profile/controller/profile_controller.dart';
import 'package:swappin_numbers/stripe/view/subscription_screen.dart';

class DeanZeroActivityScreen extends StatefulWidget {
  const DeanZeroActivityScreen({super.key});

  @override
  State<DeanZeroActivityScreen> createState() => _DeanZeroActivityScreenState();
}

class _DeanZeroActivityScreenState extends State<DeanZeroActivityScreen> {
  bool isLoading = false;
  bool isProcessingDocument = false;
  // Access ChatController lazily when needed
  ChatController get chatController => Get.find<ChatController>();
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
                      side:
                          const BorderSide(color: AppColors.primaryButtonColor),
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

  Future<void> getLoading() async {
    final storageController = chatController.localStorageController;
    final loading = await storageController.getLoading('ocr');

    if (mounted) {
      setState(() {
        isLoading = loading;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    // Load initial state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getLoading();
      // Preload data from SharedPreferences
      AppData.shared.loadFromSharedPreferences();
    });
  }

  @override
  void dispose() {
    // Ensure loading state is cleared when leaving the screen
    final storageController = chatController.localStorageController;
    if (isProcessingDocument) {
      storageController.saveLoading('ocr', false);
    }
    super.dispose();
  }

  // Process the PDF and handle navigation
  Future<void> _processPdf() async {
    final storageController = chatController.localStorageController;

    try {
      // Store processing state in shared preferences so it persists across tab changes
      await storageController.saveLoading('ocr', true);
      if (mounted) {
        setState(() {
          isLoading = true;
          isProcessingDocument = true;
        });
      }

      // Process the PDF
      final ocrController = OCRController();
      bool success = await ocrController.pickAndProcessPdf(
          mounted, setState, isLoading, isProcessingDocument);

      // // Always make sure loading flag is turned off in storage regardless of success
      await storageController.saveLoading('ocr', false);

      if (mounted) {
        setState(() {
          isLoading = false;
          isProcessingDocument = false;
        });
      }

      // Wait to ensure data is saved properly
      await AppData.shared.loadFromSharedPreferences();

      // Only navigate if successful and still mounted
      if (success && mounted) {
        // Navigate to CustomNavBar with Dean Office tab selected (index 1)
        Get.back();
        Get.offAll(() => const CustomNavBar(), arguments: 1);
      }
    } catch (e) {
      // Reset loading state - IMPORTANT: always reset in storage
      await storageController.saveLoading('ocr', false);

      if (mounted) {
        setState(() {
          isLoading = false;
          isProcessingDocument = false;
        });
      }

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
  }

  @override
  Widget build(BuildContext context) {
    const String googleUrl = "https://www.smartcredit.com/?PID=38584";

    return Scaffold(
      appBar: AppBar(
        title: Text('Upload PDF'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Get.offAll(() => const CustomNavBar());
          },
        ),
      ),
      body: (isLoading || isProcessingDocument) &&
              AppData.shared.rawTextList.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomLoadingIndicator(size: 25.w),
                  SizedBox(height: 20.h),
                  // Text(
                  //   'Processing your document...',
                  //   style: TextStyle(fontSize: 16.sp),
                  // ),
                ],
              ),
            )
          : Center(
              child: Padding(
                padding: EdgeInsets.all(10.0.r),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search,
                      size: 100,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'No recent activity here',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      'Signup to Smart Credit to see your report',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 15.sp, color: AppColors.neutralText),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      'OR ',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 15.sp, color: AppColors.neutralText),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      'Upload PDF',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 15.sp, color: AppColors.neutralText),
                    ),
                    SizedBox(height: 20.h),
                    SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryButtonColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            // Get.to(() => const Auditorium());
                            if (await canLaunchUrl(Uri.parse(googleUrl))) {
                              await launchUrl(Uri.parse(googleUrl));
                            } else {
                              throw 'Could not launch $googleUrl';
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Generate Now',
                                style: TextStyle(
                                    fontSize: 16.sp, color: Colors.white),
                              ),
                            ],
                          )),
                    ),
                    SizedBox(height: 20.h),
                    SizedBox(
                      width: double.infinity,
                      height: 50.h,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButtonColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          ProfileController profileController =
                              Get.find<ProfileController>();
                          if (profileController.userModel.value?.isSubscribed ==
                                  false &&
                              profileController.userModel.value?.hasFreeTrial ==
                                  false) {
                            _showConfirmationDialog();
                            return;
                          }
                          _processPdf();
                        },
                        child: Text(
                          'Upload PDF',
                          style:
                              TextStyle(fontSize: 16.sp, color: Colors.white),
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
