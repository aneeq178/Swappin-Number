import 'dart:developer';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:pay/pay.dart';
import 'package:swappin_numbers/constants/colors.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/profile/view/terms_and_conditions.dart';
import 'package:swappin_numbers/profile/view/privacy_policy.dart';
import '../controller/subscription_controller.dart';
import 'package:swappin_numbers/stripe/digital_wallet.dart';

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
  final SubscriptionController subscriptionController = Get.put(SubscriptionController());
  final DigitalWalletService walletService = DigitalWalletService();

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  bool isAgreed = false;
  bool isWalletInitialized = false;
  String? selectedPlanId;
  Map<String, dynamic>? selectedPlan;

  // Payment method selection
  PaymentMethod selectedPaymentMethod = PaymentMethod.card;

  @override
  void initState() {
    super.initState();
    _initializeWalletService();

    // Pre-fill user email if available
    final user = FirebaseAuth.instance.currentUser;
    if (user?.email != null) {
      emailController.text = user!.email!;
    }

    // Wait for plans to load then auto-select matching plan
    _autoSelectPlan();
  }

  Future<void> _initializeWalletService() async {
    try {
      await walletService.initialize();
      setState(() {
        isWalletInitialized = true;
      });
    } catch (e) {
      log('Error initializing wallet service: $e');
    }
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
        if (subscriptionController.isLoading.value) {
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

                // Payment Method Selection
                Text(
                  'Payment Method',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16.h),
                _buildPaymentMethodSelector(),

                SizedBox(height: 24.h),

                // Conditional rendering based on payment method
                if (selectedPaymentMethod == PaymentMethod.card)
                  _buildCardPaymentForm()
                else if (selectedPaymentMethod == PaymentMethod.googlePay && isWalletInitialized)
                  _buildDigitalWalletSection(isGooglePay: true)
                else if (selectedPaymentMethod == PaymentMethod.applePay && isWalletInitialized)
                    _buildDigitalWalletSection(isGooglePay: false),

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
                if (selectedPlan != null && selectedPlan!['totalOccurences'] != null)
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

  Widget _buildPaymentMethodSelector() {
    return Column(
      children: [
        _buildPaymentMethodOption(
          icon: Icons.credit_card,
          title: 'Credit/Debit Card',
          paymentMethod: PaymentMethod.card,
        ),
        if (Platform.isAndroid) ...[
          SizedBox(height: 12.h),
          _buildPaymentMethodOption(
            icon: Icons.wallet,
            title: 'Google Pay',
            paymentMethod: PaymentMethod.googlePay,
          ),
        ],
        if (Platform.isIOS) ...[
          SizedBox(height: 12.h),
          _buildPaymentMethodOption(
            icon: Icons.apple,
            title: 'Apple Pay',
            paymentMethod: PaymentMethod.applePay,
          ),
        ],
      ],
    );
  }

  Widget _buildPaymentMethodOption({
    required IconData icon,
    required String title,
    required PaymentMethod paymentMethod,
  }) {
    final isSelected = selectedPaymentMethod == paymentMethod;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPaymentMethod = paymentMethod;
        });
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppColors.primaryButtonColor : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8.r),
          color: isSelected ? AppColors.primaryButtonColor.withOpacity(0.05) : Colors.white,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primaryButtonColor : Colors.grey[600],
              size: 24.r,
            ),
            SizedBox(width: 12.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.primaryButtonColor : Colors.black,
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColors.primaryButtonColor,
                size: 20.r,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardPaymentForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              ),
            ),
          ],
        ),

        SizedBox(height: 16.h),

        _buildTermsAndConditions(),

        SizedBox(height: 24.h),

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
            onPressed: _processCardSubscription,
            child: Text(
              "Subscribe Now",
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDigitalWalletSection({required bool isGooglePay}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Billing Information',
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

        _buildTermsAndConditions(),

        SizedBox(height: 24.h),

        // Digital Wallet Button
        if (isGooglePay)
          GooglePayButton(
            paymentConfiguration: walletService.updateGooglePayAmount(widget.planAmount),
            paymentItems: walletService.createPaymentItems(
              amount: widget.planAmount,
              label: widget.planDescription,
            ),
            type: GooglePayButtonType.subscribe,
            width: 1.sw,
            height: 48.h,
            onPaymentResult: _onGooglePayResult,
            loadingIndicator: const Center(
              child: CircularProgressIndicator(),
            ),
          )
        else
          ApplePayButton(
            paymentConfiguration: walletService.updateApplePayAmount(widget.planAmount),
            paymentItems: walletService.createPaymentItems(
              amount: widget.planAmount,
              label: widget.planDescription,
            ),
            style: ApplePayButtonStyle.black,
            type: ApplePayButtonType.subscribe,
            width: 1.sw,
            height: 48.h,
            onPaymentResult: _onApplePayResult,
            loadingIndicator: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }

  Widget _buildTermsAndConditions() {
    return Row(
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
                          builder: (context) => const TermsOfService(),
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
                          builder: (context) => const PrivacyPolicyScreen(),
                        ),
                      );
                    },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget buildCustomInputField({
    required String label,
    required TextInputType inputType,
    required TextEditingController controller,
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
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(fontSize: 14.sp, color: Colors.grey),
          border: InputBorder.none,
        ),
        keyboardType: inputType,
      ),
    );
  }

  void _processCardSubscription() async {
    if (!_validateCardInputs()) {
      return;
    }

    try {
      final interval = selectedPlan!['interval'] ?? {};

      // Format expiry date to MMYYYY format
      final expiryParts = expiryDateController.text.split('/');
      if (expiryParts.length != 2) {
        Get.snackbar('Error', 'Invalid expiry date format. Use MM/YY');
        return;
      }

      final expMonth = expiryParts[0].padLeft(2, '0');
      final expYear = expiryParts[1].length == 2 ? '20${expiryParts[1]}' : expiryParts[1];
      final formattedExpiry = '$expMonth$expYear';

      final success = await subscriptionController.processSubscription(
        cardNumber: cardNumberController.text.trim(),
        expirationDate: formattedExpiry,
        cardCode: cvvController.text.trim(),
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        email: emailController.text.trim(),
        description: selectedPlan!['description'],
        intervalLength: interval['length'],
        intervalUnits: interval['units'],
        price: selectedPlan!['price'].toDouble(),
        totalOccurrences: selectedPlan!['totalOccurences'],
      );

      if (success) {
        // Navigate to home screen after successful subscription
        Get.offAll(() => const CustomNavBar());
      }
    } catch (e) {
      log('Error processing subscription: $e');
      Get.snackbar('Error', 'Failed to process subscription: $e');
    }
  }

  void _onGooglePayResult(Map<String, dynamic> result) async {
    if (!_validateDigitalWalletInputs()) {
      return;
    }

    try {
      log('Google Pay result: $result');

      // Process the Google Pay token
      final tokenData = walletService.processGooglePayToken(result);
      final interval = selectedPlan!['interval'] ?? {};

      // Use billing info from Google Pay if name fields are empty
      String firstName = firstNameController.text.trim();
      String lastName = lastNameController.text.trim();

      if (firstName.isEmpty || lastName.isEmpty) {
        firstName = tokenData['billingInfo']['firstName'];
        lastName = tokenData['billingInfo']['lastName'];
      }

      final success = await subscriptionController.processDigitalWalletSubscription(
        opaqueDataDescriptor: tokenData['opaqueDataDescriptor'],
        opaqueDataValue: tokenData['opaqueDataValue'],
        firstName: firstName,
        lastName: lastName,
        email: emailController.text.trim(),
        description: selectedPlan!['description'],
        intervalLength: interval['length'],
        intervalUnits: interval['units'],
        price: selectedPlan!['price'].toDouble(),
        totalOccurrences: selectedPlan!['totalOccurences'],
      );

      if (success) {
        Get.offAll(() => const CustomNavBar());
      }
    } catch (e) {
      log('Error processing Google Pay payment: $e');
      Get.snackbar('Error', 'Failed to process payment: $e');
    }
  }

  void _onApplePayResult(Map<String, dynamic> result) async {
    if (!_validateDigitalWalletInputs()) {
      return;
    }

    try {
      log('Apple Pay result: $result');

      // Process the Apple Pay token
      final tokenData = walletService.processApplePayToken(result);
      final interval = selectedPlan!['interval'] ?? {};

      // Use billing info from Apple Pay if name fields are empty
      String firstName = firstNameController.text.trim();
      String lastName = lastNameController.text.trim();

      if (firstName.isEmpty || lastName.isEmpty) {
        firstName = tokenData['billingInfo']['firstName'];
        lastName = tokenData['billingInfo']['lastName'];
      }

      final success = await subscriptionController.processDigitalWalletSubscription(
        opaqueDataDescriptor: tokenData['opaqueDataDescriptor'],
        opaqueDataValue: tokenData['opaqueDataValue'],
        firstName: firstName,
        lastName: lastName,
        email: emailController.text.trim(),
        description: selectedPlan!['description'],
        intervalLength: interval['length'],
        intervalUnits: interval['units'],
        price: selectedPlan!['price'].toDouble(),
        totalOccurrences: selectedPlan!['totalOccurences'],
      );

      if (success) {
        Get.offAll(() => const CustomNavBar());
      }
    } catch (e) {
      log('Error processing Apple Pay payment: $e');
      Get.snackbar('Error', 'Failed to process payment: $e');
    }
  }

  bool _validateCardInputs() {
    if (selectedPlanId == null || selectedPlan == null) {
      Get.snackbar('Error', 'Plan not found. Please try again or contact support.');
      return false;
    }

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

    if (!isAgreed) {
      Get.snackbar('Error', 'Please agree to the terms and conditions');
      return false;
    }

    return true;
  }

  bool _validateDigitalWalletInputs() {
    if (selectedPlanId == null || selectedPlan == null) {
      Get.snackbar('Error', 'Plan not found. Please try again or contact support.');
      return false;
    }

    if (emailController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter your email address');
      return false;
    }

    // Validate email format
    if (!GetUtils.isEmail(emailController.text.trim())) {
      Get.snackbar('Error', 'Please enter a valid email address');
      return false;
    }

    if (!isAgreed) {
      Get.snackbar('Error', 'Please agree to the terms and conditions');
      return false;
    }

    return true;
  }
}

enum PaymentMethod {
  card,
  googlePay,
  applePay,
}