import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swappin_numbers/auth/controller/auth_controller.dart';
import 'package:swappin_numbers/auth/view/create_new_acc.dart';
import 'package:swappin_numbers/auth/view/login_phone.dart';
import 'package:swappin_numbers/auth/view/membership_agreement_screen.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/common/eula_dialog.dart';
import 'package:swappin_numbers/common/membership_agreement_dialog.dart';
import 'package:swappin_numbers/common/app_data.dart';

import '../../common/custom_loading_indicator.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  _SignUpScreenState createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _controller = TextEditingController();
  final PhoneNumber _initialNumber = PhoneNumber(isoCode: 'US');
  String _phoneNumber = '+1';
  final String _phone = '';
  final authController = Get.put(AuthController());
  bool isLoading = false;
  bool _membershipAgreementSigned = false;
  Map<String, dynamic> _agreementData = {};

  @override
  void initState() {
    super.initState();
    // Check for existing agreement data when screen loads
    _checkExistingAgreement();
  }

  Future<void> _checkExistingAgreement() async {
    final bool signatureSaved = await AppData.shared.getSignatureStatus();

    if (signatureSaved) {
      // Load the actual agreement data from AuthController
      final authController = Get.find<AuthController>();
      final agreementData = await authController.getMembershipAgreement();

      setState(() {
        _membershipAgreementSigned = true;
        _agreementData = agreementData;
      });

      Get.snackbar(
        'Agreement Found',
        'Your previously signed membership agreement has been loaded.',
        backgroundColor: Colors.blue.shade100,
        colorText: Colors.blue.shade800,
      );
    }
  }

  Future<void> _showMembershipAgreementDialog() async {
    await Get.to(() => const MembershipAgreementScreen());

    // Check signature status from AppData after returning from agreement screen
    final bool signatureSaved = await AppData.shared.getSignatureStatus();

    if (signatureSaved) {
      // Load the actual agreement data from AuthController
      final authController = Get.find<AuthController>();
      final agreementData = await authController.getMembershipAgreement();

      setState(() {
        _membershipAgreementSigned = true;
        _agreementData = agreementData;
      });

      Get.snackbar(
        'Agreement Signed',
        'Welcome! You can now proceed with creating your account.',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
      );
    } else {
      // If they decline or close the agreement, show message
      Get.snackbar(
        'Agreement Required',
        'You must sign the membership agreement to create an account.',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
      );
    }
  }

  // Future<void> _clearAgreementData() async {
  //   // await authController.clearMembershipAgreement();
  //   setState(() {
  //     _membershipAgreementSigned = false;
  //     _agreementData = {};
  //   });

  //   Get.snackbar(
  //     'Agreement Cleared',
  //     'Previous agreement data has been cleared. You can now sign a new agreement.',
  //     backgroundColor: Colors.orange.shade100,
  //     colorText: Colors.orange.shade800,
  //   );
  // }

  void signUp(String phoneNumber) {
    if (!_membershipAgreementSigned) {
      Get.snackbar(
        'Agreement Required',
        'You must sign the membership agreement first.',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
      );
      _showMembershipAgreementDialog();
      return;
    }

    if (_controller.text.contains(' ')) {
      Get.snackbar('Error', 'Number cannot have white spaces in between');
    } else if (_controller.text.isEmpty) {
      Get.snackbar('Error', 'Number cannot be empty');
      log('empty number');
    } else {
      _showConfirmationDialog(_phoneNumber);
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
                      "Is this number is correct? We will send you a confirmation code there.",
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
                              authController
                                  .signUpWithPhone(
                                      _controller.text, phoneNumber)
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
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Lets Get Started!",
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                "Enter your Phone number. We will send you a confirmation code there",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF5A5555),
                ),
              ),
              SizedBox(height: 32.h),

              // Membership Agreement Status Section
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: _membershipAgreementSigned
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  border: Border.all(
                    color: _membershipAgreementSigned
                        ? Colors.green.shade300
                        : Colors.orange.shade300,
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _membershipAgreementSigned
                              ? Icons.check_circle
                              : Icons.warning_amber,
                          color: _membershipAgreementSigned
                              ? Colors.green.shade700
                              : Colors.orange.shade700,
                          size: 24.sp,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _membershipAgreementSigned
                                    ? "Membership Agreement Signed ✓"
                                    : "Membership Agreement Required",
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: _membershipAgreementSigned
                                      ? Colors.green.shade800
                                      : Colors.orange.shade800,
                                ),
                              ),
                              if (_membershipAgreementSigned) ...[
                                SizedBox(height: 4.h),
                                if (_agreementData['name'] != null &&
                                    _agreementData['name'].isNotEmpty)
                                  Text(
                                    "Signed by: ${_agreementData['name']}",
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                                if (_agreementData['date'] != null &&
                                    _agreementData['date'].isNotEmpty)
                                  Text(
                                    "Date: ${DateTime.parse(_agreementData['date']).toLocal().toString().split(' ')[0]}",
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: Colors.green.shade700,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (!_membershipAgreementSigned) ...[
                      SizedBox(height: 12.h),
                      Text(
                        "You must review and sign our membership agreement before creating your account.",
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: Colors.orange.shade800,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _showMembershipAgreementDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryButtonColor,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                          ),
                          child: Text(
                            "Sign Membership Agreement",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Great! You can now proceed with your phone number verification.",
                              style: TextStyle(
                                fontSize: 13.sp,
                                color: Colors.green.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      // SizedBox(height: 12.h),
                      // Row(
                      //   children: [
                      //     Expanded(
                      //       child: OutlinedButton(
                      //         onPressed: _showMembershipAgreementDialog,
                      //         style: OutlinedButton.styleFrom(
                      //           side: BorderSide(color: Colors.green.shade600),
                      //           padding: EdgeInsets.symmetric(vertical: 8.h),
                      //         ),
                      //         child: Text(
                      //           "View Agreement",
                      //           style: TextStyle(
                      //             color: Colors.green.shade700,
                      //             fontSize: 12.sp,
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //     SizedBox(width: 12.w),
                      //     Expanded(
                      //       child: OutlinedButton(
                      //         onPressed: () {
                      //           // Show confirmation dialog before clearing
                      //           showDialog(
                      //             context: context,
                      //             builder: (BuildContext context) {
                      //               return AlertDialog(
                      //                 title: Text(
                      //                   "Clear Agreement",
                      //                   style: TextStyle(fontSize: 16.sp),
                      //                 ),
                      //                 content: Text(
                      //                   "Are you sure you want to clear the current agreement? You'll need to sign a new one.",
                      //                   style: TextStyle(fontSize: 14.sp),
                      //                 ),
                      //                 actions: [
                      //                   TextButton(
                      //                     onPressed: () => Navigator.pop(context),
                      //                     child: Text(
                      //                       "Cancel",
                      //                       style: TextStyle(
                      //                         color: Colors.grey.shade600,
                      //                       ),
                      //                     ),
                      //                   ),
                      //                   TextButton(
                      //                     onPressed: () {
                      //                       Navigator.pop(context);
                      //                       _clearAgreementData();
                      //                     },
                      //                     child: Text(
                      //                       "Clear",
                      //                       style: TextStyle(
                      //                         color: Colors.orange.shade700,
                      //                       ),
                      //                     ),
                      //                   ),
                      //                 ],
                      //               );
                      //             },
                      //           );
                      //         },
                      //         style: OutlinedButton.styleFrom(
                      //           side: BorderSide(color: Colors.orange.shade600),
                      //           padding: EdgeInsets.symmetric(vertical: 8.h),
                      //         ),
                      //         child: Text(
                      //           "Clear Agreement",
                      //           style: TextStyle(
                      //             color: Colors.orange.shade700,
                      //             fontSize: 12.sp,
                      //           ),
                      //         ),
                      //       ),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ],
                ),
              ),

              SizedBox(height: 32.h),

              Padding(
                padding: EdgeInsets.symmetric(vertical: 10.0.r),
                child: InternationalPhoneNumberInput(
                  onInputChanged: (PhoneNumber number) {
                    print(number.phoneNumber);
                    _phoneNumber = number.dialCode ?? '+1';
                  },
                  onInputValidated: (bool value) {
                    print(value);
                  },
                  selectorConfig: const SelectorConfig(
                    selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                    leadingPadding: 0,
                    setSelectorButtonAsPrefixIcon: true,
                  ),
                  ignoreBlank: false,
                  autoValidateMode: AutovalidateMode.disabled,
                  selectorTextStyle: const TextStyle(
                    color: Colors.black,
                  ),
                  initialValue: _initialNumber,
                  textFieldController: _controller,
                  formatInput: false,
                  keyboardType: const TextInputType.numberWithOptions(
                      signed: true, decimal: true),
                  inputBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  onSaved: (PhoneNumber number) {
                    print('On Saved: $number');
                  },
                ),
              ),
              SizedBox(height: 130.h),
              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed: _membershipAgreementSigned
                      ? () => signUp(_phoneNumber)
                      : null,
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(
                        _membershipAgreementSigned
                            ? AppColors.primaryButtonColor
                            : Colors.grey),
                    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                  ),
                  child: Text(
                    _membershipAgreementSigned ? 'Sign Up' : 'Sign Up',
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
                                builder: (context) => LoginPhoneScreen(),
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
    );
  }
}
