import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auth/controller/auth_controller.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/profile/view/privacy_policy.dart';
import 'package:swappin_numbers/profile/view/terms_and_conditions.dart';

import 'login_phone.dart';

class CreateAccount extends StatefulWidget {
  const CreateAccount({super.key});

  @override
  _CreateAccountState createState() => _CreateAccountState();
}

class _CreateAccountState extends State<CreateAccount> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _passwordVisible = false;
  bool _termsAccepted = false;
  final authController = Get.put(AuthController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                Image.asset(
                  'assets/images/create_acc.jpeg', // Replace with the background image URL
                  width: double.infinity,
                  height: 1.sh,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 0.36.sh,
                  left: 0.w,
                  right: 0.w,
                  bottom: -10.h,
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Create Account",
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            "Create your account to save your progress",
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: const Color(0xFF5A5555),
                            ),
                          ),
                          SizedBox(height: 24.h),
                          Padding(
                            padding: EdgeInsets.only(bottom: 5.0.r),
                            child: Text(
                              'Full Name',
                              style: TextStyle(
                                  fontSize: 14.sp, fontWeight: FontWeight.w400),
                            ),
                          ),
                          SizedBox(
                            width: 1.sw,
                            height: 44.h,
                            child: TextField(
                              controller: _fullNameController,
                              decoration: InputDecoration(
                                // labelText: 'Full Name',
                                suffixIcon: const Icon(Icons.person_outline),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Padding(
                            padding: EdgeInsets.only(bottom: 5.0.r),
                            child: Text(
                              'Email',
                              style: TextStyle(
                                  fontSize: 14.sp, fontWeight: FontWeight.w400),
                            ),
                          ),
                          SizedBox(
                            width: 1.sw,
                            height: 44.h,
                            child: TextField(
                              controller: _emailController,
                              decoration: InputDecoration(
                                // labelText: 'Email Address',
                                suffixIcon: const Icon(Icons.email_outlined),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Padding(
                            padding: EdgeInsets.only(bottom: 5.0.r),
                            child: Text(
                              'Password',
                              style: TextStyle(
                                  fontSize: 14.sp, fontWeight: FontWeight.w400),
                            ),
                          ),
                          SizedBox(
                            width: 1.sw,
                            height: 44.h,
                            child: TextField(
                              controller: _passwordController,
                              obscureText: !_passwordVisible,
                              decoration: InputDecoration(
                                focusColor: Colors.blue,

                                // labelText: 'Password',
                                // prefixIcon: Icon(Icons.lock),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _passwordVisible
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _passwordVisible = !_passwordVisible;
                                    });
                                  },
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Checkbox(
                                // checkColor: AppColors.primaryButtonColor,
                                fillColor: const WidgetStatePropertyAll(
                                    AppColors.primaryButtonColor),
                                value: _termsAccepted,
                                onChanged: (bool? value) {
                                  setState(() {
                                    _termsAccepted = value ?? false;
                                  });
                                },
                              ),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    text: 'By continuing you agree to our ',
                                    style: TextStyle(
                                        color: Colors.black,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w400),
                                    children: [
                                      TextSpan(
                                        text: 'Terms & Condition',
                                        style: TextStyle(
                                          color: AppColors.primaryButtonColor,
                                          decoration: TextDecoration.underline,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.sp,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            // Navigate to Terms & Condition page
                                            Navigator.push(context, MaterialPageRoute(builder: (context)=>TermsOfService()));
                                          },
                                      ),
                                      const TextSpan(
                                        text: ' and ',
                                        style: TextStyle(
                                          color: Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'Privacy Policy',
                                        style: TextStyle(
                                          color: AppColors.primaryButtonColor,
                                          decoration: TextDecoration.underline,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.sp,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () {
                                            // Naviganav=te to Privacy Policy page
                                            Navigator.push(context, MaterialPageRoute(builder: (context)=>PrivacyPolicyScreen()));
                                          },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 24.h),
                          SizedBox(
                            width: double.infinity,
                            height: 52.h,
                            child: ElevatedButton(
                              onPressed: _termsAccepted
                                  ? () {
                                      authController.linkEmailAndPassword(
                                        _emailController.text,
                                        _passwordController.text,
                                        _fullNameController.text,
                                        context,
                                      );
                                    }
                                  : null,
                              style: ButtonStyle(
                                backgroundColor: WidgetStateProperty.all(
                                    _termsAccepted
                                        ? AppColors.primaryButtonColor
                                        : Colors.grey),
                                shape: WidgetStateProperty.all<
                                    RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                ),
                              ),
                              child: Text(
                                'Sign Up Now',
                                style: TextStyle(
                                    fontSize: 16.sp,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Center(
                            child: RichText(
                              text: TextSpan(
                                text: "Already Have an Account? ",
                                style: TextStyle(
                                  color: const Color(0xFF5A5555),
                                  fontSize: 14.sp,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Login',
                                    style: const TextStyle(
                                      color: Colors.orange,
                                      decoration: TextDecoration.underline,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                LoginPhoneScreen(),
                                          ),
                                        );
                                        // Handle login action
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
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
