import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:pay/pay.dart';

class DigitalWalletService {
  static final DigitalWalletService _instance = DigitalWalletService._internal();
  factory DigitalWalletService() => _instance;
  DigitalWalletService._internal();

  // Payment configurations
  late final PaymentConfiguration _googlePayConfig;
  late final PaymentConfiguration _applePayConfig;
  bool _isInitialized = false;

  late String _googlePayConfigJson;
  late String _applePayConfigJson;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _googlePayConfigJson = await rootBundle.loadString('assets/payment/google_pay_config.json');
      _googlePayConfig = PaymentConfiguration.fromJsonString(_googlePayConfigJson);

      _applePayConfigJson = await rootBundle.loadString('assets/payment/apple_pay_config.json');
      _applePayConfig = PaymentConfiguration.fromJsonString(_applePayConfigJson);

      _isInitialized = true;
    } catch (e) {
      rethrow;
    }
  }


  /// Get Google Pay configuration
  PaymentConfiguration get googlePayConfig {
    if (!_isInitialized) {
      throw Exception('DigitalWalletService not initialized. Call initialize() first.');
    }
    return _googlePayConfig;
  }

  /// Get Apple Pay configuration
  PaymentConfiguration get applePayConfig {
    if (!_isInitialized) {
      throw Exception('DigitalWalletService not initialized. Call initialize() first.');
    }
    return _applePayConfig;
  }

  /// Create payment items for the transaction
  List<PaymentItem> createPaymentItems({
    required double amount,
    required String label,
  }) {
    return [
      PaymentItem(
        label: label,
        amount: amount.toStringAsFixed(2),
        status: PaymentItemStatus.final_price,
      ),
    ];
  }

  /// Process Google Pay token
  Map<String, dynamic> processGooglePayToken(Map<String, dynamic> paymentData) {
    try {
      log('Processing Google Pay token: $paymentData');

      // Extract payment method data
      final paymentMethodData = paymentData['paymentMethodData'];
      final tokenizationData = paymentMethodData['tokenizationData'];
      final token = jsonDecode(tokenizationData['token']);

      // Extract billing information
      final info = paymentMethodData['info'];
      final billingAddress = info['billingAddress'];

      return {
        'opaqueDataDescriptor': 'COMMON.GOOGLE.INAPP.PAYMENT',
        'opaqueDataValue': token['signature'],
        'billingInfo': {
          'firstName': billingAddress['name']?.split(' ').first ?? '',
          'lastName': billingAddress['name']?.split(' ').last ?? '',
          'address': billingAddress['address1'] ?? '',
          'city': billingAddress['locality'] ?? '',
          'state': billingAddress['administrativeArea'] ?? '',
          'zip': billingAddress['postalCode'] ?? '',
          'country': billingAddress['countryCode'] ?? 'US',
        }
      };
    } catch (e) {
      log('Error processing Google Pay token: $e');
      rethrow;
    }
  }

  /// Process Apple Pay token
  Map<String, dynamic> processApplePayToken(Map<String, dynamic> paymentData) {
    try {
      log('Processing Apple Pay token: $paymentData');

      // Extract payment token
      final token = paymentData['token'];
      final paymentData_token = token['paymentData'];

      // Extract billing information
      final billingContact = paymentData['billingContact'];

      return {
        'opaqueDataDescriptor': 'COMMON.APPLE.INAPP.PAYMENT',
        'opaqueDataValue': base64Encode(utf8.encode(jsonEncode(paymentData_token))),
        'billingInfo': {
          'firstName': billingContact['givenName'] ?? '',
          'lastName': billingContact['familyName'] ?? '',
          'address': billingContact['addressLines']?[0] ?? '',
          'city': billingContact['locality'] ?? '',
          'state': billingContact['administrativeArea'] ?? '',
          'zip': billingContact['postalCode'] ?? '',
          'country': billingContact['countryCode'] ?? 'US',
        }
      };
    } catch (e) {
      log('Error processing Apple Pay token: $e');
      rethrow;
    }
  }

  PaymentConfiguration updateGooglePayAmount(double amount) {
    final configMap = jsonDecode(_googlePayConfigJson);

    configMap['data']['transactionInfo']['totalPrice'] = amount.toStringAsFixed(2);
    configMap['data']['transactionInfo']['totalPriceStatus'] = 'FINAL';

    return PaymentConfiguration.fromJsonString(jsonEncode(configMap));
  }


  /// Update Apple Pay config with amount
  PaymentConfiguration updateApplePayAmount(double amount) {
    // Apple Pay amount is set through PaymentItem, so we return the base config
    return _applePayConfig;
  }
}