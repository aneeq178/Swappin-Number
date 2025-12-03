import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:pay/pay.dart';

class DigitalWalletService {
  static final DigitalWalletService _instance = DigitalWalletService._internal();
  factory DigitalWalletService() => _instance;
  DigitalWalletService._internal();

  // Payment configurations
  PaymentConfiguration? _googlePayConfig;
  PaymentConfiguration? _applePayConfig;
  bool _isInitialized = false;

  String? _googlePayConfigJson;
  String? _applePayConfigJson;

  Future<void> initialize() async {
    if (_isInitialized) {
      log('Wallet service already initialized');
      return;
    }

    try {
      log('Initializing wallet service...');

      // Try to load Google Pay config
      try {
        _googlePayConfigJson = await rootBundle.loadString('assets/payment/google_pay_config.json');

        // Validate JSON before creating config
        final testParse = jsonDecode(_googlePayConfigJson!);
        log('Google Pay JSON structure: ${testParse.keys}');

        _googlePayConfig = PaymentConfiguration.fromJsonString(_googlePayConfigJson!);
        log('✓ Google Pay config loaded successfully');
      } catch (e) {
        log('✗ Failed to load Google Pay config: $e');
        throw Exception('Google Pay config not found or invalid. Error: $e');
      }

      // Try to load Apple Pay config
      try {
        _applePayConfigJson = await rootBundle.loadString('assets/payment/apple_pay_config.json');
        _applePayConfig = PaymentConfiguration.fromJsonString(_applePayConfigJson!);
        log('✓ Apple Pay config loaded successfully');
      } catch (e) {
        log('✗ Failed to load Apple Pay config: $e');
        // Apple Pay is optional for Android, so we don't throw here
        log('Apple Pay not available (OK for Android-only)');
      }

      _isInitialized = true;
      log('✓ Wallet service initialized successfully');
    } catch (e) {
      log('✗ Fatal error initializing wallet service: $e');
      _isInitialized = false;
      rethrow;
    }
  }

  /// Check if service is initialized
  bool get isInitialized => _isInitialized;

  /// Get Google Pay configuration
  PaymentConfiguration get googlePayConfig {
    if (!_isInitialized || _googlePayConfig == null) {
      throw Exception('DigitalWalletService not initialized. Call initialize() first.');
    }
    return _googlePayConfig!;
  }

  /// Get Apple Pay configuration
  PaymentConfiguration get applePayConfig {
    if (!_isInitialized || _applePayConfig == null) {
      throw Exception('DigitalWalletService not initialized. Call initialize() first.');
    }
    return _applePayConfig!;
  }

  /// Create payment items for the transaction
  List<PaymentItem> createPaymentItems({
    required double amount,
    required String label,
  }) {
    log('Creating payment items: $label - \$${amount.toStringAsFixed(2)}');
    return [
      PaymentItem(
        label: label,
        amount: amount.toStringAsFixed(2),
        status: PaymentItemStatus.final_price,
      ),
    ];
  }

  /// Update Google Pay config with amount - FIXED NULL SAFETY
  PaymentConfiguration updateGooglePayAmount(double amount) {
    try {
      log('Updating Google Pay amount to: \$${amount.toStringAsFixed(2)}');

      if (_googlePayConfigJson == null || _googlePayConfigJson!.isEmpty) {
        log('✗ Google Pay config JSON is null or empty');
        throw Exception('Google Pay config not loaded properly');
      }

      // Parse JSON safely
      final configMap = jsonDecode(_googlePayConfigJson!) as Map<String, dynamic>;

      if (configMap['data'] == null) {
        log('✗ Config data is null');
        throw Exception('Invalid Google Pay config structure: data is null');
      }

      final data = Map<String, dynamic>.from(configMap['data'] as Map);

      if (data['transactionInfo'] == null) {
        log('✗ Transaction info is null');
        throw Exception('Invalid Google Pay config structure: transactionInfo is null');
      }

      final transactionInfo = Map<String, dynamic>.from(data['transactionInfo'] as Map);

      // Update the values
      transactionInfo['totalPrice'] = amount.toStringAsFixed(2);
      transactionInfo['totalPriceStatus'] = 'FINAL';

      // Put back into structure
      data['transactionInfo'] = transactionInfo;
      configMap['data'] = data;

      final updatedJson = jsonEncode(configMap);
      log('✓ Updated Google Pay config successfully');
      log('Updated JSON: $updatedJson');

      return PaymentConfiguration.fromJsonString(updatedJson);
    } catch (e) {
      log('✗ Error updating Google Pay amount: $e');
      log('Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  /// Update Apple Pay config with amount
  PaymentConfiguration updateApplePayAmount(double amount) {
    log('Apple Pay amount: \$${amount.toStringAsFixed(2)} (set via PaymentItems)');
    return applePayConfig;
  }

  /// Process Google Pay token
  Map<String, dynamic> processGooglePayToken(Map<String, dynamic> paymentData) {
    try {
      log('Processing Google Pay token...');
      log('Payment data structure: ${paymentData.keys}');

      if (paymentData['paymentMethodData'] == null) {
        throw Exception('paymentMethodData is null');
      }

      final paymentMethodData = paymentData['paymentMethodData'] as Map<String, dynamic>;

      if (paymentMethodData['tokenizationData'] == null) {
        throw Exception('tokenizationData is null');
      }

      final tokenizationData = paymentMethodData['tokenizationData'] as Map<String, dynamic>;
      final tokenString = tokenizationData['token'] as String;

      final base64Token = base64Encode(utf8.encode(tokenString));
      log('✓ Generated base64 token for Google Pay');

      final info = paymentMethodData['info'] as Map<String, dynamic>?;
      final billingAddress = info?['billingAddress'] as Map<String, dynamic>?;
      final name = billingAddress?['name'] as String? ?? '';
      final nameParts = name.split(' ');

      return {
        'digitalPaymentProvider': 'google_pay',
        'digitalPaymentProviderToken': base64Token,
        'billingInfo': {
          'firstName': nameParts.isNotEmpty ? nameParts.first : '',
          'lastName': nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '',
          'address': billingAddress?['address1'] as String? ?? '',
          'city': billingAddress?['locality'] as String? ?? '',
          'state': billingAddress?['administrativeArea'] as String? ?? '',
          'zip': billingAddress?['postalCode'] as String? ?? '',
          'country': billingAddress?['countryCode'] as String? ?? 'US',
        }
      };
    } catch (e) {
      log('✗ Error processing Google Pay token: $e');
      rethrow;
    }
  }

  /// Process Apple Pay token
  Map<String, dynamic> processApplePayToken(Map<String, dynamic> paymentData) {
    try {
      log('Processing Apple Pay token...');

      final token = paymentData['token'] as Map<String, dynamic>;
      final paymentDataToken = token['paymentData'];

      final base64Token = base64Encode(utf8.encode(jsonEncode(paymentDataToken)));
      log('✓ Generated base64 token for Apple Pay');

      final billingContact = paymentData['billingContact'] as Map<String, dynamic>?;

      return {
        'digitalPaymentProvider': 'apple_pay',
        'digitalPaymentProviderToken': base64Token,
        'billingInfo': {
          'firstName': billingContact?['givenName'] as String? ?? '',
          'lastName': billingContact?['familyName'] as String? ?? '',
          'address': (billingContact?['addressLines'] as List?)?.first as String? ?? '',
          'city': billingContact?['locality'] as String? ?? '',
          'state': billingContact?['administrativeArea'] as String? ?? '',
          'zip': billingContact?['postalCode'] as String? ?? '',
          'country': billingContact?['countryCode'] as String? ?? 'US',
        }
      };
    } catch (e) {
      log('✗ Error processing Apple Pay token: $e');
      rethrow;
    }
  }
}