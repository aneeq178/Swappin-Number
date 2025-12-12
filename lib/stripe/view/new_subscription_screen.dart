import 'dart:developer';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pay/pay.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/profile/view/terms_and_conditions.dart';
import 'package:swappin_numbers/profile/view/privacy_policy.dart';
import '../controller/subscription_controller.dart';
import '../services/payment_service.dart';
import 'subscription_success_screen.dart';
import 'package:swappin_numbers/profile/controller/profile_controller.dart';

class NewSubscriptionScreen extends StatefulWidget {
  final String planDescription;
  final double planAmount;
  final bool isAnnual;

  const NewSubscriptionScreen({
    super.key,
    required this.planDescription,
    required this.planAmount,
    required this.isAnnual,
  });

  @override
  _NewSubscriptionScreenState createState() => _NewSubscriptionScreenState();
}

class _NewSubscriptionScreenState extends State<NewSubscriptionScreen> {
  final SubscriptionController subscriptionController =
      Get.put(SubscriptionController());
  final PaymentService paymentService = PaymentService.instance;

  // Get ProfileController to access user's name from Firestore
  ProfileController? _profileController;
  String? _userFirstName;

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  bool isAgreed = false;
  String? selectedPlanId;
  Map<String, dynamic>? selectedPlan;
  bool isPaymentProcessing = false;

  // Payment availability flags
  bool isGooglePayAvailable = false;
  bool isApplePayAvailable = false;

  // Payment configurations
  PaymentConfiguration? googlePayConfig;
  PaymentConfiguration? applePayConfig;

  @override
  void initState() {
    super.initState();
    // Pre-fill user email and name if available
    final user = FirebaseAuth.instance.currentUser;
    if (user?.email != null) {
      emailController.text = user!.email!;
    }
    if (user?.displayName != null) {
      final nameParts = user!.displayName!.split(' ');
      if (nameParts.isNotEmpty) {
        firstNameController.text = nameParts[0];
        if (nameParts.length > 1) {
          lastNameController.text = nameParts.sublist(1).join(' ');
        }
      }
    }

    // Wait for plans to load then auto-select matching plan
    _autoSelectPlan();

    // Initialize payment methods
    _initializePaymentMethods();

    // Load user name from Firestore
    _loadUserName();
  }

  /// Load user's actual name from Firestore via ProfileController
  Future<void> _loadUserName() async {
    try {
      _profileController = Get.find<ProfileController>();
    } catch (e) {
      _profileController = Get.put(ProfileController());
    }

    // Wait for profile to load
    await Future.delayed(const Duration(milliseconds: 300));

    final user = _profileController?.userModel.value;
    if (user != null && user.name.isNotEmpty) {
      final nameParts = user.name.split(' ');
      setState(() {
        _userFirstName = nameParts.isNotEmpty ? nameParts[0] : null;
        // If text fields are empty, pre-fill with Firestore data
        if (firstNameController.text.isEmpty && nameParts.isNotEmpty) {
          firstNameController.text = nameParts[0];
        }
        if (lastNameController.text.isEmpty && nameParts.length > 1) {
          lastNameController.text = nameParts.sublist(1).join(' ');
        }
      });
    }
  }

  /// Get the user's first name, prioritizing text field, then Firestore, then Firebase Auth
  String _getUserFirstName() {
    if (firstNameController.text.trim().isNotEmpty) {
      return firstNameController.text.trim();
    }
    if (_userFirstName != null && _userFirstName!.isNotEmpty) {
      return _userFirstName!;
    }
    final displayName = FirebaseAuth.instance.currentUser?.displayName;
    if (displayName != null && displayName.isNotEmpty) {
      return displayName.split(' ').first;
    }
    return 'Customer';
  }

  void _autoSelectPlan() async {
    // Wait a bit for the controller to load plans
    await Future.delayed(const Duration(milliseconds: 500));

    // Find matching plan based on user's selection
    final matchingPlan = _findMatchingPlan();
    if (matchingPlan != null) {
      setState(() {
        selectedPlanId = matchingPlan['id'];
        selectedPlan = matchingPlan;
      });
    }
  }

  Future<void> _initializePaymentMethods() async {
    await paymentService.initialize();

    // Load Google Pay config for Android
    if (Platform.isAndroid) {
      try {
        final configString = await rootBundle.loadString(
          'assets/payment/google_pay_config.json',
        );
        googlePayConfig = PaymentConfiguration.fromJsonString(configString);
        setState(() {
          isGooglePayAvailable = paymentService.isGooglePayAvailable;
        });
      } catch (e) {
        log('Error loading Google Pay config: $e');
      }
    }

    // Load Apple Pay config for iOS
    if (Platform.isIOS) {
      try {
        final configString = await rootBundle.loadString(
          'assets/payment/apple_pay_config.json',
        );
        applePayConfig = PaymentConfiguration.fromJsonString(configString);
        setState(() {
          isApplePayAvailable = paymentService.isApplePayAvailable;
        });
      } catch (e) {
        log('Error loading Apple Pay config: $e');
      }
    }
  }

  Map<String, dynamic>? _findMatchingPlan() {
    for (var plan in subscriptionController.availablePlans) {
      final interval = plan['interval'] ?? {};

      // Match based on user's selection
      if (widget.isAnnual) {
        // For annual plans, look for yearly plans or monthly plans with 12 occurrences
        if ((interval['units'] == 'months' && interval['length'] == 12) ||
            (interval['units'] == 'years' && interval['length'] == 1)) {
          if (plan['price'] == widget.planAmount) {
            return plan;
          }
        }
      } else {
        // For monthly plans, look for monthly interval
        if (interval['units'] == 'months' && interval['length'] == 1) {
          if (plan['price'] == widget.planAmount) {
            return plan;
          }
        }
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Subscribe to Plan',
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Obx(() {
        if (subscriptionController.isLoading.value || isPaymentProcessing) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Selected Plan Display
                Text(
                  'Selected Plan',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16.h),
                _buildSelectedPlanDisplay(),

                SizedBox(height: 24.h),

                // Card Information Section
                Text(
                  'Card Information',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16.h),

                buildCustomInputField(
                  label: 'First Name',
                  inputType: TextInputType.text,
                  controller: firstNameController,
                ),
                SizedBox(height: 16.h),

                buildCustomInputField(
                  label: 'Last Name',
                  inputType: TextInputType.text,
                  controller: lastNameController,
                ),
                SizedBox(height: 16.h),

                buildCustomInputField(
                  label: 'Email',
                  inputType: TextInputType.emailAddress,
                  controller: emailController,
                ),
                SizedBox(height: 16.h),

                buildCustomInputField(
                  label: 'Card Number',
                  inputType: TextInputType.number,
                  controller: cardNumberController,
                ),
                SizedBox(height: 16.h),

                Row(
                  children: [
                    Expanded(
                      child: buildCustomInputField(
                        label: 'MM/YY',
                        inputType: TextInputType.text,
                        controller: expiryDateController,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: buildCustomInputField(
                        label: 'CVV',
                        inputType: TextInputType.number,
                        controller: cvvController,
                        obscureText: true,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16.h),

                // Terms and Conditions
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: isAgreed,
                      onChanged: (bool? value) {
                        setState(() {
                          isAgreed = value ?? false;
                        });
                      },
                    ),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          text: 'I agree to the ',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 14.sp,
                          ),
                          children: [
                            TextSpan(
                              text: 'Terms & Conditions',
                              style: TextStyle(
                                color: AppColors.primaryButtonColor,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w600,
                                fontSize: 14.sp,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const TermsOfService(),
                                    ),
                                  );
                                },
                            ),
                            TextSpan(
                              text: ' and ',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 14.sp,
                              ),
                            ),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(
                                color: AppColors.primaryButtonColor,
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w600,
                                fontSize: 14.sp,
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

                // Subscribe Button (Card Payment)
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
                    onPressed: _processCardPayment,
                    child: Text(
                      "Pay Now",
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 24.h),

                // Digital Wallets Section (Google Pay / Apple Pay) - Now below card payment
                if (isGooglePayAvailable || isApplePayAvailable) ...[
                  SizedBox(height: 16.h),
                  _buildDividerWithText('OR PAY WITH DIGITAL WALLET'),
                  SizedBox(height: 16.h),
                  _buildDigitalWalletSection(),
                ],

                SizedBox(height: 20.h),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSelectedPlanDisplay() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primaryButtonColor, width: 2),
        borderRadius: BorderRadius.circular(8.r),
        color: AppColors.primaryButtonColor.withOpacity(0.1),
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: AppColors.primaryButtonColor,
            size: 24.r,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.planDescription,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${widget.planAmount.toStringAsFixed(2)} ${widget.isAnnual ? 'per year' : 'per month'}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (selectedPlan != null &&
                    selectedPlan!['totalOccurences'] != null)
                  Text(
                    'Total payments: ${selectedPlan!['totalOccurences']}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey[500],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDigitalWalletSection() {
    // Check if device is a tablet/iPad (width >= 600dp)
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 600;

    // Count available payment methods
    final hasGooglePay = isGooglePayAvailable && googlePayConfig != null;
    final hasApplePay = isApplePayAvailable && applePayConfig != null;
    final hasBothMethods = hasGooglePay && hasApplePay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Payment',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12.h),

        // Responsive layout for payment buttons
        if (isTablet && hasBothMethods)
          // Tablet with both methods: side by side, taking only required space
          Row(
            children: [
              if (hasGooglePay) _buildGooglePayButton(fullWidth: false),
              if (hasBothMethods) SizedBox(width: 12.w),
              if (hasApplePay) _buildApplePayButton(fullWidth: false),
            ],
          )
        else if (isTablet)
          // Tablet with single method: take only required space
          Row(
            children: [
              if (hasGooglePay) _buildGooglePayButton(fullWidth: false),
              if (hasApplePay) _buildApplePayButton(fullWidth: false),
            ],
          )
        else
          // Phone: stack vertically, full width
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (hasGooglePay) _buildGooglePayButton(fullWidth: true),
              if (hasApplePay) _buildApplePayButton(fullWidth: true),
            ],
          ),
      ],
    );
  }

  Widget _buildGooglePayButton({bool fullWidth = true}) {
    final button = GooglePayButton(
      paymentConfiguration: googlePayConfig!,
      paymentItems: PaymentService.createPaymentItems(
        widget.planAmount,
        'Swappin Numbers Academy Subscription',
      ),
      type: GooglePayButtonType.subscribe,
      margin: EdgeInsets.zero,
      onPaymentResult: _handleGooglePayResult,
      loadingIndicator: const Center(
        child: CircularProgressIndicator(),
      ),
      onError: (error) {
        log('Google Pay error: $error');
        Get.snackbar('Error', 'Google Pay failed. Please try card payment.');
      },
    );

    // Wrap button with TOS validation
    final wrappedButton = Stack(
      children: [
        // Disable button if TOS not agreed
        IgnorePointer(
          ignoring: !isAgreed,
          child: Opacity(
            opacity: isAgreed ? 1.0 : 0.6,
            child: fullWidth
                ? SizedBox(width: double.infinity, child: button)
                : button,
          ),
        ),
        // Show error when tapping disabled button
        if (!isAgreed)
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                Get.snackbar(
                  'Agreement Required',
                  'Please agree to the Terms & Conditions and Privacy Policy to continue.',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.red.shade100,
                  colorText: Colors.red.shade900,
                );
              },
              child: Container(color: Colors.transparent),
            ),
          ),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: wrappedButton,
    );
  }

  Widget _buildApplePayButton({bool fullWidth = true}) {
    final button = ApplePayButton(
      paymentConfiguration: applePayConfig!,
      paymentItems: PaymentService.createPaymentItems(
        widget.planAmount,
        'Swappin Numbers Academy',
      ),
      type: ApplePayButtonType.subscribe,
      margin: EdgeInsets.zero,
      onPaymentResult: _handleApplePayResult,
      loadingIndicator: const Center(
        child: CircularProgressIndicator(),
      ),
      onError: (error) {
        log('Apple Pay error: $error');
        Get.snackbar('Error', 'Apple Pay failed. Please try card payment.');
      },
    );

    // Wrap button with TOS validation
    final wrappedButton = Stack(
      children: [
        // Disable button if TOS not agreed
        IgnorePointer(
          ignoring: !isAgreed,
          child: Opacity(
            opacity: isAgreed ? 1.0 : 0.6,
            child: fullWidth
                ? SizedBox(width: double.infinity, child: button)
                : button,
          ),
        ),
        // Show error when tapping disabled button
        if (!isAgreed)
          Positioned.fill(
            child: GestureDetector(
              onTap: () {
                Get.snackbar(
                  'Agreement Required',
                  'Please agree to the Terms & Conditions and Privacy Policy to continue.',
                  snackPosition: SnackPosition.TOP,
                  backgroundColor: Colors.red.shade100,
                  colorText: Colors.red.shade900,
                );
              },
              child: Container(color: Colors.transparent),
            ),
          ),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: wrappedButton,
    );
  }

  Widget _buildDividerWithText(String text) {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.grey[400])),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            text,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(child: Divider(color: Colors.grey[400])),
      ],
    );
  }

  Widget buildCustomInputField({
    required String label,
    required TextInputType inputType,
    required TextEditingController controller,
    bool obscureText = false,
  }) {
    return Container(
      width: 1.sw,
      height: 44.h,
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        border: Border.all(width: 1, color: Colors.grey),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(fontSize: 14.sp, color: Colors.grey),
          border: InputBorder.none,
        ),
        keyboardType: inputType,
      ),
    );
  }

  /// Handle Google Pay payment result
  Future<void> _handleGooglePayResult(Map<String, dynamic> result) async {
    if (!_validateTermsAgreement()) return;

    setState(() => isPaymentProcessing = true);

    try {
      log('Processing Google Pay result');

      // Extract payment token
      final paymentToken =
          result['paymentMethodData']?['tokenizationData']?['token'];

      if (paymentToken == null) {
        Get.snackbar('Error', 'Failed to get payment token from Google Pay');
        return;
      }

      // Call subscription controller to create subscription via Firebase Functions
      final subscriptionResult =
          await subscriptionController.createGooglePaySubscription(
        planId: selectedPlanId!,
        paymentToken: paymentToken,
        firstName: _getUserFirstName(),
        email: emailController.text.trim(),
      );

      if (subscriptionResult['success'] == true) {
        _navigateToSuccess();
      }
      // Error messages are handled by the controller
    } catch (e) {
      log('Error processing Google Pay: $e');
      Get.snackbar('Error', 'Payment failed. Please try again.');
    } finally {
      setState(() => isPaymentProcessing = false);
    }
  }

  /// Handle Apple Pay payment result
  Future<void> _handleApplePayResult(Map<String, dynamic> result) async {
    if (!_validateTermsAgreement()) return;

    setState(() => isPaymentProcessing = true);

    try {
      log('Processing Apple Pay result');

      // The result contains payment data from Apple Pay
      final paymentData = result['token'] ?? result;

      // Call subscription controller to create subscription via Firebase Functions
      final subscriptionResult =
          await subscriptionController.createApplePaySubscription(
        planId: selectedPlanId!,
        paymentData: paymentData is Map<String, dynamic> ? paymentData : result,
        firstName: _getUserFirstName(),
        email: emailController.text.trim(),
      );

      if (subscriptionResult['success'] == true) {
        _navigateToSuccess();
      }
      // Error messages are handled by the controller
    } catch (e) {
      log('Error processing Apple Pay: $e');
      Get.snackbar('Error', 'Payment failed. Please try again.');
    } finally {
      setState(() => isPaymentProcessing = false);
    }
  }

  /// Process card payment
  ///
  /// Note: This requires Accept.js for tokenization on web.
  /// For mobile, this is handled differently - we need to collect card data
  /// and send it to a tokenization endpoint first.
  ///
  /// TODO: Implement mobile card tokenization or use a different approach
  /// For now, this shows an error guiding users to use digital wallets on mobile.
  void _processCardPayment() async {
    if (!_validateInputs()) return;

    setState(() => isPaymentProcessing = true);

    try {
      // For card payments on mobile, we need to use Accept.js or similar
      // This is more complex on Flutter as Accept.js is designed for web
      //
      // Options:
      // 1. Use WebView to load Accept.js (complex)
      // 2. Use Authorize.Net mobile SDK (deprecated)
      // 3. Guide users to use Google Pay / Apple Pay on mobile
      //
      // For now, we'll show a message about card payments being processed

      Get.snackbar(
        'Card Payment',
        'Processing card payment...',
        duration: const Duration(seconds: 2),
      );

      // TODO: Implement proper card tokenization for mobile
      // For now, mobile users should be encouraged to use Google Pay / Apple Pay
      // This requires additional server-side work to support direct card input

      Get.snackbar(
        'Info',
        'For the best experience on mobile, please use ${Platform.isAndroid ? 'Google Pay' : 'Apple Pay'} above.',
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      log('Error processing card payment: $e');
      Get.snackbar('Error', 'Failed to process payment: $e');
    } finally {
      setState(() => isPaymentProcessing = false);
    }
  }

  bool _validateTermsAgreement() {
    if (!isAgreed) {
      Get.snackbar(
        'Agreement Required',
        'Please agree to the Terms & Conditions and Privacy Policy to continue.',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return false;
    }
    if (selectedPlanId == null || selectedPlan == null) {
      Get.snackbar('Error', 'Plan not found. Please try again.');
      return false;
    }
    return true;
  }

  bool _validateInputs() {
    if (!_validateTermsAgreement()) return false;

    if (firstNameController.text.trim().isEmpty ||
        lastNameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        cardNumberController.text.trim().isEmpty ||
        expiryDateController.text.trim().isEmpty ||
        cvvController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please fill out all fields');
      return false;
    }

    // Validate email format
    if (!GetUtils.isEmail(emailController.text.trim())) {
      Get.snackbar('Error', 'Please enter a valid email address');
      return false;
    }

    // Validate card number (basic check)
    if (cardNumberController.text.trim().length < 13) {
      Get.snackbar('Error', 'Please enter a valid card number');
      return false;
    }

    // Validate expiry date format
    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(expiryDateController.text.trim())) {
      Get.snackbar('Error', 'Please enter expiry date in MM/YY format');
      return false;
    }

    // Validate CVV
    if (cvvController.text.trim().length < 3) {
      Get.snackbar('Error', 'Please enter a valid CVV');
      return false;
    }

    return true;
  }

  void _navigateToSuccess() {
    Get.offAll(() => const SubscriptionSuccessScreen());
  }
}
