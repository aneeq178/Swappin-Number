import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pinput/pinput.dart';
import 'package:swappin_numbers/auth/controller/auth_controller.dart';
import 'package:swappin_numbers/auth/view/login_phone.dart';
import 'package:swappin_numbers/auth/view/membership_agreement_screen.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/profile/view/privacy_policy.dart';
import 'package:swappin_numbers/profile/view/terms_and_conditions.dart';

class CombinedSignUpScreen extends StatefulWidget {
  const CombinedSignUpScreen({super.key});

  @override
  _CombinedSignUpScreenState createState() => _CombinedSignUpScreenState();
}

class _CombinedSignUpScreenState extends State<CombinedSignUpScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final PhoneNumber _initialNumber = PhoneNumber(isoCode: 'US');
  
  String _phoneNumber = '+1';
  bool _passwordVisible = false;
  bool _termsAccepted = false;
  bool _isLoadingOtp = false;
  bool _agreementSigned = false;
  bool _phoneVerified = false;
  bool _isAutoVerifying = false; // Track if auto-verification is happening
  bool _navigationPending = false; // Prevent multiple navigations
  
  final authController = Get.put(AuthController());

  // OTP related
  final TextEditingController otpController = TextEditingController();
  bool _isVerifyingOtp = false;

  @override
  void initState() {
    super.initState();
    _checkExistingAgreement();
    _checkPhoneVerificationStatus();
    _loadFormData();
    _setupFormListeners();
  }

  Future<void> _loadFormData() async {
    final formData = await AppData.shared.loadSignupFormData();
    if (mounted) {
      setState(() {
        if (formData['fullName'] != null) {
          _fullNameController.text = formData['fullName'] as String;
        }
        if (formData['email'] != null) {
          _emailController.text = formData['email'] as String;
        }
        if (formData['password'] != null) {
          _passwordController.text = formData['password'] as String;
        }
        if (formData['phone'] != null) {
          _phoneController.text = formData['phone'] as String;
        }
        if (formData['phoneCode'] != null) {
          _phoneNumber = formData['phoneCode'] as String;
        }
        if (formData['termsAccepted'] != null) {
          _termsAccepted = formData['termsAccepted'] as bool;
        }
      });
    }
  }

  void _setupFormListeners() {
    // Save form data whenever fields change
    _fullNameController.addListener(_saveFormData);
    _emailController.addListener(_saveFormData);
    _passwordController.addListener(_saveFormData);
    _phoneController.addListener(_saveFormData);
  }

  Future<void> _saveFormData() async {
    // Save form data to preserve state during navigation
    await AppData.shared.saveSignupFormData(
      fullName: _fullNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
      phoneCode: _phoneNumber,
      termsAccepted: _termsAccepted,
    );
  }
  
  Future<void> _restoreFormDataIfNeeded() async {
    // Restore form data if fields appear empty after navigation
    final formData = await AppData.shared.loadSignupFormData();
    
    if (mounted && formData.isNotEmpty) {
      // Only restore if current fields are empty (defensive check)
      bool needsRestore = false;
      
      if (_fullNameController.text.isEmpty && formData['fullName'] != null && (formData['fullName'] as String).isNotEmpty) {
        needsRestore = true;
      }
      
      if (needsRestore) {
        setState(() {
          if (formData['fullName'] != null) {
            _fullNameController.text = formData['fullName'] as String;
          }
          if (formData['email'] != null) {
            _emailController.text = formData['email'] as String;
          }
          if (formData['password'] != null) {
            _passwordController.text = formData['password'] as String;
          }
          if (formData['phone'] != null) {
            _phoneController.text = formData['phone'] as String;
          }
          if (formData['phoneCode'] != null) {
            _phoneNumber = formData['phoneCode'] as String;
          }
          if (formData['termsAccepted'] != null) {
            _termsAccepted = formData['termsAccepted'] as bool;
          }
        });
      }
    }
  }

  Future<void> _checkExistingAgreement() async {
    // No longer checking local storage - agreement is handled as part of flow
    // Agreement status is now managed by local state variable _agreementSigned
  }

  Future<void> _checkPhoneVerificationStatus() async {
    // Check if user is authenticated via phone (has phone but no email)
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.phoneNumber != null && (user.email == null || user.email!.isEmpty)) {
      // User is authenticated via phone but hasn't completed signup
      setState(() {
        _phoneVerified = true;
      });
    }
  }

  @override
  void dispose() {
    // Remove listeners before disposing
    _fullNameController.removeListener(_saveFormData);
    _emailController.removeListener(_saveFormData);
    _passwordController.removeListener(_saveFormData);
    _phoneController.removeListener(_saveFormData);
    
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  Future<void> _showMembershipAgreementDialog() async {
    // Prevent multiple navigations
    if (_navigationPending) {
      return;
    }
    
    _navigationPending = true;
    
    // Small delay to ensure OTP modal is fully closed and state is stable
    await Future.delayed(const Duration(milliseconds: 300));
    
    // Save form data before navigating to preserve state
    await _saveFormData();
    
    // Navigate to agreement screen with callback
    final result = await Get.to(() => MembershipAgreementScreen(
      onAgreementSigned: () {
        // This gets called immediately when signature is saved
        if (mounted) {
          setState(() {
            _agreementSigned = true;
          });
        }
      },
    ));
    
    // Restore form data after returning (defensive check)
    await _restoreFormDataIfNeeded();
    
    _navigationPending = false;

    // Check if agreement was signed (result will be true if signed, false if declined)
    final bool agreementSigned = result == true;

    if (agreementSigned) {
      // Already set in callback, just show message
      Get.snackbar(
        'Agreement Signed',
        'Click "Complete Sign Up" to finish creating your account.',
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade800,
        duration: const Duration(seconds: 4),
      );
    } else {
      // User declined or closed without signing
      setState(() {
        _agreementSigned = false;
      });
      
      Get.snackbar(
        'Agreement Required',
        'You must sign the membership agreement to complete signup.',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
        duration: const Duration(seconds: 3),
      );
    }
  }

  bool _validateBasicFields() {
    if (_fullNameController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter your full name');
      return false;
    }

    if (_emailController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter your email');
      return false;
    }

    bool isEmailValid = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
        .hasMatch(_emailController.text.trim());
    if (!isEmailValid) {
      Get.snackbar('Error', 'Please enter a valid email address');
      return false;
    }

    if (_passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter a password');
      return false;
    }

    if (_passwordController.text.length < 6) {
      Get.snackbar('Error', 'Password must be at least 6 characters');
      return false;
    }

    if (_phoneController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter your phone number');
      return false;
    }

    if (_phoneController.text.contains(' ')) {
      Get.snackbar('Error', 'Phone number cannot contain spaces');
      return false;
    }

    if (!_termsAccepted) {
      Get.snackbar('Error', 'Please accept the terms and conditions');
      return false;
    }

    return true;
  }

  Future<void> _handleSignUp() async {
    // Validate basic fields first
    if (!_validateBasicFields()) {
      return;
    }

    // Check if phone is verified
    if (!_phoneVerified) {
      // If phone not verified, start phone verification
      setState(() {
        _isLoadingOtp = true;
      });
    } else if (!_agreementSigned) {
      // If phone verified but agreement not signed, show agreement
      Get.snackbar(
        'Agreement Required',
        'Please sign the membership agreement to continue.',
        backgroundColor: Colors.orange.shade100,
        colorText: Colors.orange.shade800,
      );
      _showMembershipAgreementDialog();
      return;
    } else {
      // Both phone verified and agreement signed, complete signup
      _completeSignUp();
      return;
    }

    // If we reach here, we're starting phone verification

    // Initiate phone verification first
    try {
      await authController.signUpWithPhoneCombined(
        _phoneController.text,
        _phoneNumber,
        onCodeSent: () {
          setState(() {
            _isLoadingOtp = false;
          });
          _showOtpModal();
        },
        onError: (String error) {
          setState(() {
            _isLoadingOtp = false;
          });
          Get.snackbar('Error', error);
        },
        onAutoVerified: () {
          // Check if widget is still mounted
          if (!mounted) return;
          
          setState(() {
            _isLoadingOtp = false;
            _phoneVerified = true;
            _isAutoVerifying = true;
          });
          
          // Use WidgetsBinding to ensure frame is rendered before navigation
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            
            // Add delay to ensure state is stable before navigating
            Future.delayed(const Duration(milliseconds: 800), () {
              if (mounted && _isAutoVerifying && !_navigationPending) {
                _isAutoVerifying = false;
                // After auto verification, show membership agreement
                _showMembershipAgreementDialog();
              }
            });
          });
        },
      );
    } catch (e) {
      setState(() {
        _isLoadingOtp = false;
      });
      Get.snackbar('Error', 'Failed to send OTP: $e');
    }
  }

  void _showOtpModal() {
    // Clear previous OTP
    otpController.clear();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            // PinTheme for default styling
            final defaultPinTheme = PinTheme(
              width: 50.w,
              height: 56.h,
              textStyle: TextStyle(
                fontSize: 22.sp,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(12.r),
              ),
            );

            // PinTheme for focused state
            final focusedPinTheme = defaultPinTheme.copyDecorationWith(
              border: Border.all(color: AppColors.primaryButtonColor, width: 2),
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.white,
            );

            // PinTheme for completed state
            final submittedPinTheme = defaultPinTheme.copyDecorationWith(
              border: Border.all(color: Colors.green, width: 2),
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.green.shade50,
            );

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
                    SizedBox(height: 32.h),
                    Pinput(
                      length: 6,
                      controller: otpController,
                      defaultPinTheme: defaultPinTheme,
                      focusedPinTheme: focusedPinTheme,
                      submittedPinTheme: submittedPinTheme,
                      showCursor: true,
                      onCompleted: (pin) {
                        // Auto-verify when complete
                        if (pin.length == 6) {
                          _verifyOtpAndComplete(setModalState, pin);
                        }
                      },
                      onChanged: (value) {
                        // Optional: Add any change handling
                      },
                    ),
                    SizedBox(height: 32.h),
                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: _isVerifyingOtp
                          ? const Center(child: CustomLoadingIndicator(size: 30))
                          : ElevatedButton(
                              onPressed: () {
                                String otp = otpController.text.trim();
                                if (otp.length == 6) {
                                  _verifyOtpAndComplete(setModalState, otp);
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
                        otpController.clear();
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

  Future<void> _verifyOtpAndComplete(StateSetter setModalState, String otp) async {
    setModalState(() {
      _isVerifyingOtp = true;
    });
    
    try {
      await authController.verifyOTPCombined(
        otp,
        onSuccess: () {
          setModalState(() {
            _isVerifyingOtp = false;
          });
          otpController.clear();
          Navigator.pop(context); // Close OTP modal
          
          setState(() {
            _phoneVerified = true;
          });
          
          // After OTP verified, show membership agreement
          _showMembershipAgreementDialog();
        },
        onError: (String error) {
          setModalState(() {
            _isVerifyingOtp = false;
          });
          Get.snackbar('Error', error);
          // Clear OTP on error so user can re-enter
          otpController.clear();
        },
      );
    } catch (e) {
      setModalState(() {
        _isVerifyingOtp = false;
      });
      Get.snackbar('Error', 'OTP verification failed: $e');
      // Clear OTP on error so user can re-enter
      otpController.clear();
    }
  }

  Future<void> _completeSignUp() async {
    try {
      // Clear form data before completing signup
      await AppData.shared.clearSignupFormData();
      
      // Link email and password to complete account creation
      // Note: linkEmailAndPassword handles its own loading dialog
      await authController.linkEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text,
        _fullNameController.text.trim(),
        context,
      );
    } catch (e) {
      // If there's any error, ensure we're back to a clean state
      Get.snackbar(
        'Error',
        'Failed to complete signup. Please try again.',
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
      );
    }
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
                "Create Account",
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                "Fill in your details and verify your phone number",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF5A5555),
                ),
              ),
              SizedBox(height: 24.h),

              // Full Name Field
              Padding(
                padding: EdgeInsets.only(bottom: 5.0.r),
                child: Text(
                  'Full Name',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              SizedBox(
                width: 1.sw,
                height: 44.h,
                child: TextField(
                  controller: _fullNameController,
                  decoration: InputDecoration(
                    suffixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Email Field
              Padding(
                padding: EdgeInsets.only(bottom: 5.0.r),
                child: Text(
                  'Email',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              SizedBox(
                width: 1.sw,
                height: 44.h,
                child: TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    suffixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),

              // Password Field
              Padding(
                padding: EdgeInsets.only(bottom: 5.0.r),
                child: Text(
                  'Password',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              SizedBox(
                width: 1.sw,
                height: 44.h,
                child: TextField(
                  controller: _passwordController,
                  obscureText: !_passwordVisible,
                  decoration: InputDecoration(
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

              // Phone Number Field
              Padding(
                padding: EdgeInsets.only(bottom: 5.0.r),
                child: Text(
                  'Phone Number',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              InternationalPhoneNumberInput(
                onInputChanged: (PhoneNumber number) {
                  _phoneNumber = number.dialCode ?? '+1';
                  _saveFormData(); // Save when phone number changes
                },
                onInputValidated: (bool value) {},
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
                textFieldController: _phoneController,
                formatInput: false,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                  decimal: true,
                ),
                inputBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                onSaved: (PhoneNumber number) {},
              ),
              SizedBox(height: 24.h),

              // Terms and Conditions Checkbox
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Checkbox(
                    fillColor: const WidgetStatePropertyAll(
                        AppColors.primaryButtonColor),
                    value: _termsAccepted,
                    onChanged: (bool? value) {
                      setState(() {
                        _termsAccepted = value ?? false;
                      });
                      _saveFormData(); // Save when checkbox changes
                    },
                  ),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: 'By continuing you agree to our ',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                        ),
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
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const TermsOfService(),
                                  ),
                                );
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
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const PrivacyPolicyScreen(),
                                  ),
                                );
                              },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.h),

              // Status Indicators
              if (_phoneVerified || _agreementSigned) ...[
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: [
                      if (_phoneVerified) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green.shade700,
                              size: 20.sp,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                'Phone Number Verified ✓',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_phoneVerified && _agreementSigned)
                        SizedBox(height: 12.h),
                      if (_agreementSigned) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Colors.green.shade700,
                              size: 20.sp,
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Text(
                                'Membership Agreement Signed ✓',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
              ],

              // Sign Up Button
              SizedBox(
                width: double.infinity,
                height: 52.h,
                child: _isLoadingOtp
                    ? const Center(child: CustomLoadingIndicator(size: 30))
                    : ElevatedButton(
                        onPressed: _phoneVerified && _agreementSigned
                            ? _completeSignUp
                            : _phoneVerified && !_agreementSigned
                                ? _showMembershipAgreementDialog
                                : _handleSignUp,
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.all(
                              AppColors.primaryButtonColor),
                          shape:
                              WidgetStateProperty.all<RoundedRectangleBorder>(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                        ),
                        child: Text(
                          _phoneVerified && _agreementSigned
                              ? 'Complete Sign Up'
                              : _phoneVerified
                                  ? 'Sign Agreement'
                                  : 'Verify Phone Number',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
              SizedBox(height: 16.h),

              // Login Link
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
                                builder: (context) => const LoginPhoneScreen(),
                              ),
                            );
                          },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }
}

