import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swappin_numbers/auth/view/create_new_acc.dart';
import 'package:swappin_numbers/auth/view/login_email.dart';
import 'package:swappin_numbers/auth/view/signup.dart';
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
  final String _phone = '';
  final authController = Get.put(AuthController());
  bool isLoading = false;
  @override
  void initState() {
    // TODO: implement initState
    // _phoneNumber=_initialNumber.phoneNumber.toString();
    super.initState();
  }

  void signUp(String phoneNumber) {
    if (_controller.text.contains(' ')) {
      Get.snackbar('Error', 'Number cannot have white spaces in between');
    } else if (_controller.text.isEmpty) {
      Get.snackbar('Error', 'Number cannot be empty');
    } else {
      log('isLoading?????????: $isLoading');
      if (!isLoading) {
        _showConfirmationDialog(_phoneNumber);
      }
    }
  }

  void _showConfirmationDialog(String phoneNumber) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
            builder: (BuildContext context, StateSetter setStateDialog) {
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
                  Padding(
                    padding: EdgeInsets.all(8.0.r),
                    child: Row(
                      children: [
                        // Country flag icon
                        SizedBox(width: 8.w),
                        Text(
                          phoneNumber, // You can dynamically set this based on selected country code
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // SizedBox(width: 8.w),
                        Text(
                          _controller.text,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Padding(
                    padding: EdgeInsets.all(20.0.r),
                    child: Text(
                      "Is this number is correct We will send you a confirmation code there.",
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 32.h),
                  SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: isLoading
                        ? const CustomLoadingIndicator(
                            size: 30,
                          )
                        : CupertinoButton(
                            color: AppColors.primaryButtonColor,
                            onPressed: () {
                              setStateDialog(() {
                                isLoading = true;
                              });
                              log('isloading: $isLoading');
                              authController
                                  .loginSignUpWithPhone(
                                      phoneNumber, _controller.text)
                                  .then((value) {
                                setStateDialog(() {
                                  isLoading = false;
                                });
                              }).catchError((error) {
                                setStateDialog(() {
                                  isLoading = false;
                                });
                              });
                            },
                            child: Text(
                              'Confirm',
                              style: TextStyle(
                                  fontSize: 16.sp, color: Colors.white),
                            ),
                          ),
                  ),
                  SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    height: 52.h,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context); // Close the dialog
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                            color: AppColors.primaryButtonColor),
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
        });
      },
    );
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
                child: CupertinoButton(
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
                            Get.to(SignUpScreen());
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
