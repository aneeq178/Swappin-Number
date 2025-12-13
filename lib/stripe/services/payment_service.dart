import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pay/pay.dart';
import '../controller/subscription_controller.dart';

/// Payment Service for handling Google Pay and Apple Pay payments
///
/// This service follows the same pattern as the web application:
/// - Uses platform-native payment sheets (Google Pay / Apple Pay)
/// - Sends payment tokens to Firebase Functions for secure processing
/// - All Authorize.Net communication happens server-side
class PaymentService {
  static PaymentService? _instance;

  Pay? _googlePayClient;
  Pay? _applePayClient;

  bool _isGooglePayReady = false;
  bool _isApplePayReady = false;

  PaymentService._internal();

  static PaymentService get instance {
    _instance ??= PaymentService._internal();
    return _instance!;
  }

  /// Initialize payment clients
  Future<void> initialize() async {
    await _initializeGooglePay();
    await _initializeApplePay();
  }

  /// Check if Google Pay is available
  bool get isGooglePayAvailable => _isGooglePayReady && Platform.isAndroid;

  /// Check if Apple Pay is available
  bool get isApplePayAvailable => _isApplePayReady && Platform.isIOS;

  /// Initialize Google Pay client
  Future<void> _initializeGooglePay() async {
    if (!Platform.isAndroid) {
      log('Google Pay: Not on Android, skipping initialization');
      return;
    }

    try {
      final configString =
          await rootBundle.loadString('assets/payment/google_pay_config.json');
      final config = json.decode(configString);

      _googlePayClient = Pay({
        PayProvider.google_pay:
            PaymentConfiguration.fromJsonString(configString),
      });

      // Check if Google Pay is available on this device
      _isGooglePayReady =
          await _googlePayClient!.userCanPay(PayProvider.google_pay);
      log('Google Pay ready: $_isGooglePayReady');
    } catch (e) {
      log('Error initializing Google Pay: $e');
      _isGooglePayReady = false;
    }
  }

  /// Initialize Apple Pay client
  Future<void> _initializeApplePay() async {
    if (!Platform.isIOS) {
      log('Apple Pay: Not on iOS, skipping initialization');
      return;
    }

    try {
      final configString =
          await rootBundle.loadString('assets/payment/apple_pay_config.json');

      _applePayClient = Pay({
        PayProvider.apple_pay:
            PaymentConfiguration.fromJsonString(configString),
      });

      // Check if Apple Pay is available on this device
      _isApplePayReady =
          await _applePayClient!.userCanPay(PayProvider.apple_pay);
      log('Apple Pay ready: $_isApplePayReady');
    } catch (e) {
      log('Error initializing Apple Pay: $e');
      _isApplePayReady = false;
    }
  }

  /// Get Google Pay payment configuration for the pay button
  PaymentConfiguration? getGooglePayConfig() {
    if (!isGooglePayAvailable) return null;

    try {
      // The config will be loaded by the button itself
      return null; // Return null since we load from asset
    } catch (e) {
      log('Error getting Google Pay config: $e');
      return null;
    }
  }

  /// Process Google Pay payment
  ///
  /// Returns payment result from Firebase Functions or error
  Future<Map<String, dynamic>> processGooglePayPayment({
    required String planId,
    required double amount,
    required String firstName,
    required String email,
    required SubscriptionController subscriptionController,
  }) async {
    if (!isGooglePayAvailable || _googlePayClient == null) {
      return {
        'success': false,
        'error': 'Google Pay is not available on this device'
      };
    }

    try {
      log('Starting Google Pay payment for amount: $amount');

      // Create payment items
      final paymentItems = [
        PaymentItem(
          label: 'Swappin Numbers Academy Subscription',
          amount: amount.toStringAsFixed(2),
          status: PaymentItemStatus.final_price,
        ),
      ];

      // Show Google Pay sheet and get payment result
      final result = await _googlePayClient!.showPaymentSelector(
        PayProvider.google_pay,
        paymentItems,
      );

      log('Google Pay result received');

      // Extract the payment token from the result
      final paymentToken =
          result['paymentMethodData']?['tokenizationData']?['token'];

      if (paymentToken == null || paymentToken.isEmpty) {
        return {
          'success': false,
          'error': 'Failed to get payment token from Google Pay'
        };
      }

      // Send to Firebase Functions for processing
      return await subscriptionController.createGooglePaySubscription(
        planId: planId,
        paymentToken: paymentToken,
        firstName: firstName,
        email: email,
      );
    } catch (e) {
      log('Google Pay error: $e');

      // Handle user cancellation
      if (e.toString().contains('canceled') ||
          e.toString().contains('cancelled')) {
        return {
          'success': false,
          'error': 'Payment was cancelled',
          'cancelled': true
        };
      }

      return {
        'success': false,
        'error': 'Google Pay payment failed. Please try again.'
      };
    }
  }

  /// Process Apple Pay payment
  ///
  /// Returns payment result from Firebase Functions or error
  Future<Map<String, dynamic>> processApplePayPayment({
    required String planId,
    required double amount,
    required String planDescription,
    required String firstName,
    required String email,
    required SubscriptionController subscriptionController,
  }) async {
    if (!isApplePayAvailable || _applePayClient == null) {
      return {
        'success': false,
        'error': 'Apple Pay is not available on this device'
      };
    }

    try {
      log('Starting Apple Pay payment for amount: $amount');

      // Create payment items
      final paymentItems = [
        PaymentItem(
          label: 'Swappin Numbers Academy',
          amount: amount.toStringAsFixed(2),
          status: PaymentItemStatus.final_price,
        ),
      ];

      // Show Apple Pay sheet and get payment result
      final result = await _applePayClient!.showPaymentSelector(
        PayProvider.apple_pay,
        paymentItems,
      );

      // DEBUG: Log the entire result structure to understand the format
      log('Apple Pay raw result: $result');
      log('Apple Pay result type: ${result.runtimeType}');
      log('Apple Pay result keys: ${result.keys.toList()}');

      // The Flutter pay package returns a structure like:
      // { token: { paymentData: {...}, paymentMethod: {...}, transactionIdentifier: ... } }
      // We need to extract the paymentData object like the web app does:
      // Web: event.payment.token.paymentData

      // Extract the token object first
      final token = result['token'];
      log('Apple Pay token: $token');
      log('Apple Pay token type: ${token.runtimeType}');

      if (token == null) {
        return {
          'success': false,
          'error': 'Failed to get payment token from Apple Pay'
        };
      }

      // Now extract paymentData from the token
      // This matches what the web app sends: window.btoa(JSON.stringify(event.payment.token.paymentData))
      Map<String, dynamic> paymentData;

      if (token is Map<String, dynamic>) {
        log('Token keys: ${token.keys.toList()}');

        // Check if paymentData exists within token (standard Apple Pay structure)
        if (token.containsKey('paymentData')) {
          paymentData = token['paymentData'] is Map<String, dynamic>
              ? token['paymentData'] as Map<String, dynamic>
              : token;
          log('Extracted paymentData from token.paymentData');
        } else {
          // If no paymentData key, the token itself might be the paymentData
          paymentData = token;
          log('Using token as paymentData directly');
        }
      } else if (token is String) {
        // Token might already be a string (pre-encoded)
        log('Token is a String, using directly');
        paymentData = {'data': token};
      } else {
        return {'success': false, 'error': 'Unexpected Apple Pay token format'};
      }

      log('Final paymentData to send: $paymentData');

      // Send to Firebase Functions for processing
      return await subscriptionController.createApplePaySubscription(
        planId: planId,
        paymentData: paymentData,
        firstName: firstName,
        email: email,
      );
    } catch (e) {
      log('Apple Pay error: $e');

      // Handle user cancellation
      if (e.toString().contains('canceled') ||
          e.toString().contains('cancelled')) {
        return {
          'success': false,
          'error': 'Payment was cancelled',
          'cancelled': true
        };
      }

      return {
        'success': false,
        'error': 'Apple Pay payment failed. Please try again.'
      };
    }
  }

  /// Create payment items for the pay button
  static List<PaymentItem> createPaymentItems(double amount, String label) {
    return [
      PaymentItem(
        label: label,
        amount: amount.toStringAsFixed(2),
        status: PaymentItemStatus.final_price,
      ),
    ];
  }
}
