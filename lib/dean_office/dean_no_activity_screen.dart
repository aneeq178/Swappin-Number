import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auditorium/auditorium_home.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/dean_office/controller/ocr_controller.dart';
import 'package:swappin_numbers/dean_office/view/credit_report.dart';
import 'package:swappin_numbers/dean_office/view/dean_zero_activity_screen.dart';
import 'package:swappin_numbers/frat_houuse/controller/frat_house_controller.dart';
import 'package:url_launcher/url_launcher.dart';

import '../ai_buddy/controller/chat_controller.dart';
import '../profile/controller/profile_controller.dart';
import '../stripe/view/subscription_screen.dart';

class DeanOfficeNoActivity extends StatefulWidget {
  const DeanOfficeNoActivity({super.key});

  @override
  State<DeanOfficeNoActivity> createState() => _DeanOfficeNoActivityState();
}

class _DeanOfficeNoActivityState extends State<DeanOfficeNoActivity> {
  @override
  void initState() {
    super.initState();
    // Immediately redirect to the new screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.off(() => const DeanZeroActivityScreen());
    });
  }

  @override
  Widget build(BuildContext context) {
    // Display a loading indicator or an empty container while redirecting
    return Scaffold(
      body: Center(
        child: CustomLoadingIndicator(size: 25.w), // Or const SizedBox.shrink()
      ),
    );
  }
}
