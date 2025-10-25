import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:swappin_numbers/auth/view/login_email.dart';
import 'package:swappin_numbers/auth/view/combined_signup.dart';
import 'package:swappin_numbers/constants/colors.dart';

import '../../common/custom_loading_indicator.dart';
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
  
  // OTP related
  List<String> otpValues = List.filled(6, '');
  List<TextEditingController> otpControllers =
      List.generate(6, (index) => TextEditingController());
  bool _isVerifyingOtp = false;
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    for (var controller in otpControllers) {
      controller.dispose();
    }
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
          _showOtpModal();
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
        },
      );
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      Get.snackbar('Error', 'Failed to send OTP: $e');
    }
  }

  void _showOtpModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Enter OTP',
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Please enter the 6-digit code sent to your phone',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF5A5555),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (index) => _buildOtpBox(index, setModalState)),
                    ),
                    SizedBox(height: 32.h),
                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: _isVerifyingOtp
                          ? const Center(child: CustomLoadingIndicator(size: 30))
                          : ElevatedButton(
                              onPressed: () {
                                String otp = otpValues.join('');
                                if (otp.length == 6) {
                                  _verifyOtpAndComplete(setModalState);
                                } else {
                                  Get.snackbar('Error', 'Please enter complete OTP');
                                }
                              },
                              style: ButtonStyle(
                                backgroundColor: WidgetStateProperty.all(
                                    AppColors.primaryButtonColor),
                                shape: WidgetStateProperty.all<
                                    RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                ),
                              ),
                              child: Text(
                                'Verify OTP',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                    ),
                    SizedBox(height: 16.h),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOtpBox(int index, StateSetter setModalState) {
    return SizedBox(
      width: 45.w,
      child: TextField(
        controller: otpControllers[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        decoration: InputDecoration(
          counterText: '',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
        onChanged: (value) {
          if (value.length == 1) {
            otpValues[index] = value;
            if (index < 5) {
              FocusScope.of(context).nextFocus();
            }
          } else if (value.isEmpty) {
            otpValues[index] = '';
            if (index > 0) {
              FocusScope.of(context).previousFocus();
            }
          }
          setModalState(() {});
        },
      ),
    );
  }

  Future<void> _verifyOtpAndComplete(StateSetter setModalState) async {
    setModalState(() {
      _isVerifyingOtp = true;
    });

    String otp = otpValues.join('');
    
    try {
      await authController.verifyLoginOTPCombined(
        otp,
        onSuccess: () {
          setModalState(() {
            _isVerifyingOtp = false;
          });
          Navigator.pop(context); // Close OTP modal
          // User will be navigated to home screen automatically
        },
        onError: (String error) {
          setModalState(() {
            _isVerifyingOtp = false;
          });
          Get.snackbar('Error', error);
        },
      );
    } catch (e) {
      setModalState(() {
        _isVerifyingOtp = false;
      });
      Get.snackbar('Error', 'OTP verification failed: $e');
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
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => LoginEmailScreen(),
                    ),
                  );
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
