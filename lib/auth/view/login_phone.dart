import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:swappin_numbers/auth/view/auth_page.dart';
import 'package:swappin_numbers/auth/view/login_email.dart';
import 'package:swappin_numbers/auth/view/combined_signup.dart';
import 'package:swappin_numbers/auth/view/otp_screen.dart';
import 'package:swappin_numbers/constants/colors.dart';

import '../../common/custom_loading_indicator.dart';
import '../../common/nav_bar.dart';
import '../controller/auth_controller.dart';

class LoginPhoneScreen extends StatefulWidget {
  const LoginPhoneScreen({super.key});

  @override
  _LoginPhoneScreenState createState() => _LoginPhoneScreenState();
}

class _LoginPhoneScreenState extends State<LoginPhoneScreen> {
  final TextEditingController _controller = TextEditingController();
  final PhoneNumber _initialNumber = PhoneNumber(isoCode: 'US');
  String _phoneNumber = '+1';
  final authController = Get.put(AuthController());
  bool isLoading = false;
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void signUp(String phoneNumber) {
    if (_controller.text.contains(' ')) {
      Get.snackbar('Error', 'Number cannot have white spaces in between');
    } else if (_controller.text.isEmpty) {
      Get.snackbar('Error', 'Number cannot be empty');
    } else {
      if (!isLoading) {
        _handleLogin();
      }
    }
  }

  Future<void> _handleLogin() async {
    setState(() {
      isLoading = true;
    });

    // Initiate phone verification
    try {
      await authController.loginWithPhoneCombined(
        _controller.text,
        _phoneNumber,
        onCodeSent: () {
          setState(() {
            isLoading = false;
          });
          // Navigate to old OTP screen
          Get.to(() => const OtpScreen(login: true));
        },
        onError: (String error) {
          setState(() {
            isLoading = false;
          });
          Get.snackbar('Error', error);
        },
        onAutoVerified: () {
          setState(() {
            isLoading = false;
          });
          // Auto-verified, user will be logged in automatically
          // Navigate to CustomNavBar after successful auto-verification
          Get.offAll(() => const AuthPage(), predicate: (_) => false);
        },
      );
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      Get.snackbar('Error', 'Failed to send OTP: $e');
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        // leading: IconButton(
        //   icon: Icon(Icons.arrow_back),
        //   onPressed: () {
        //     // Handle back button press
        //   },
        // ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome Back",
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                "Enter your Phone number associated with your Swappin Numbers Academy Accademy",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF5A5555),
                ),
              ),
              SizedBox(height: 10.h),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10.0.r),
                child: const Text(
                  'Telephone',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(width: 1, color: Colors.black),
                ),
                child: Padding(
                  padding: EdgeInsets.all(1.r),
                  child: Row(
                    children: [
                      // Country Code Picker
                      Expanded(
                        child: InternationalPhoneNumberInput(
                          onInputChanged: (PhoneNumber number) {
                            log(number.phoneNumber.toString());
                            _phoneNumber = number.phoneNumber ?? '';
                            // log(number.isoCode.toString());
                          },
                          selectorConfig: const SelectorConfig(
                            selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                            showFlags: true,
                          ),
                          ignoreBlank: false,
                          autoValidateMode: AutovalidateMode.disabled,
                          selectorTextStyle: TextStyle(fontSize: 14.sp),
                          initialValue: _initialNumber,
                          // textFieldController: _controller,
                          formatInput: false,
                          inputDecoration: const InputDecoration(
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            hintText: '',
                          ),
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: true,
                            decimal: true,
                          ),
                        ),
                      ),
                      // Phone Number Text Field
                      SizedBox(
                        width: 0.50.sw,
                        // height: 48.h,
                        child: TextField(
                          controller: _controller,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: '4151234567',
                            hintStyle: TextStyle(
                              fontSize: 14.sp,
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      // Telephone Icon
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.0.r),
                        child: const Icon(
                          Icons.phone,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 32.h),
              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: isLoading
                    ? const Center(child: CustomLoadingIndicator(size: 30))
                    : CupertinoButton(
                        color: AppColors.primaryButtonColor,
                        onPressed: () => signUp(_controller.text),
                        child: Text(
                          'Continue',
                          style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w700),
                        ),
                      ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 8.r),
                    child: SizedBox(
                      width: 0.40.sw,
                      child: Divider(
                        thickness: 1.r,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10.0.r),
                    child: const Text('or'),
                  ),
                  SizedBox(
                    width: 0.4.sw,
                    child: Divider(
                      thickness: 1.r,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 36.h),
              GestureDetector(
                onTap: () {
                  Get.to(() => const LoginEmailScreen());
                },
                child: Container(
                  width: 1.sw,
                  height: 52.h,
                  decoration: BoxDecoration(
                      border:
                          Border.all(width: 1, color: const Color(0xFFE3E3E3)),
                      borderRadius: BorderRadius.circular(8.r)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.email_outlined,
                        size: 20.r,
                      ),
                      SizedBox(
                        width: 10.w,
                      ),
                      Text(
                        'Continue With Email',
                        style: TextStyle(
                            fontSize: 16.sp, fontWeight: FontWeight.w700),
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Center(
                child: RichText(
                  text: TextSpan(
                    text: "Don't Have an Account? ",
                    style: TextStyle(
                        color: const Color(0xFF5A5555), fontSize: 14.sp),
                    children: [
                      TextSpan(
                        text: 'Sign Up',
                        style: TextStyle(
                          color: Colors.orange,
                          fontSize: 14.sp,
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w600,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Get.to(const CombinedSignUpScreen());
                          },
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
