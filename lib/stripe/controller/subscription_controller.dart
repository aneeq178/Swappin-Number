import 'dart:convert';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/environment.dart';

/// Subscription Controller
///
/// Follows the same secure pattern as the web application:
/// - All payment processing is handled by Firebase Functions
/// - No direct calls to Authorize.Net from the client
/// - No manual Firestore updates for subscription data (handled by Firebase Functions)
/// - Supports credit card, Google Pay, and Apple Pay payments
class SubscriptionController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var isLoading = false.obs;
  var availablePlans = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchPlans();
  }

  /// Get authentication token from Firebase Auth or SharedPreferences
  Future<String?> getAuthToken() async {
    try {
      // Try to get token from Firebase Auth current user first
      final user = _auth.currentUser;
      if (user != null) {
        return await user.getIdToken();
      }

      // Fallback to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('authToken');
    } catch (e) {
      log('Error getting auth token: $e');
      return null;
    }
  }

  /// Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Fetch available plans from Firebase
  Future<void> fetchPlans() async {
    try {
      isLoading.value = true;
      QuerySnapshot snapshot = await _firestore.collection('plans').get();

      availablePlans.value = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id; // Add document ID to the data
        return data;
      }).toList();

      log('Fetched ${availablePlans.length} plans from Firebase');
    } catch (e) {
      log('Error fetching plans: $e');
      Get.snackbar('Error', 'Failed to fetch subscription plans');
    } finally {
      isLoading.value = false;
    }
  }

  /// Find plan by user selection criteria
  Map<String, dynamic>? findPlan({
    required String description,
    required int intervalLength,
    required String intervalUnits,
    required double price,
    required int totalOccurrences,
  }) {
    try {
      for (var plan in availablePlans) {
        Map<String, dynamic> interval = plan['interval'] ?? {};

        bool matches = plan['description'] == description &&
            interval['length'] == intervalLength &&
            interval['units'] == intervalUnits &&
            plan['price'] == price &&
            plan['totalOccurences'] == totalOccurrences;

        if (matches) {
          return plan;
        }
      }
      return null;
    } catch (e) {
      log('Error finding plan: $e');
      return null;
    }
  }

  /// Find plan by ID
  Map<String, dynamic>? findPlanById(String planId) {
    try {
      for (var plan in availablePlans) {
        if (plan['id'] == planId) {
          return plan;
        }
      }
      return null;
    } catch (e) {
      log('Error finding plan by ID: $e');
      return null;
    }
  }

  /// Create subscription with credit card payment
  ///
  /// This method uses Accept.js opaque data (tokenized card) to create a subscription.
  /// The Firebase function handles:
  /// - Creating the subscription with Authorize.Net
  /// - Updating the user's Firestore document
  /// - Generating referral codes
  Future<Map<String, dynamic>> createCardSubscription({
    required String planId,
    required Map<String, dynamic> opaqueData,
    required String firstName,
    required String lastName,
    required String email,
  }) async {
    try {
      isLoading.value = true;

      final userId = currentUserId;
      if (userId == null) {
        return {'success': false, 'error': 'Please log in to continue.'};
      }

      final token = await getAuthToken();
      if (token == null || token.isEmpty) {
        return {'success': false, 'error': 'Please log in again to continue.'};
      }

      final payload = {
        "planId": planId,
        "opaqueData": {
          "dataDescriptor": opaqueData['dataDescriptor'],
          "dataValue": opaqueData['dataValue'],
        },
        "customer": {
          "firstName": firstName,
          "lastName": lastName,
          "email": email,
          "userId": userId,
        }
      };

      log('Creating card subscription with payload: ${json.encode(payload)}');

      final response = await http.post(
        Uri.parse(Environment.subscriptionApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(payload),
      );

      log('Subscription response: ${response.statusCode} - ${response.body}');

      return _handleSubscriptionResponse(response);
    } catch (e) {
      log('Error creating card subscription: $e');
      return {'success': false, 'error': _parseErrorMessage(e.toString())};
    } finally {
      isLoading.value = false;
    }
  }

  /// Create subscription with Google Pay
  ///
  /// Follows the same pattern as the web app's handleGPayPaymentCallback.
  /// The Firebase function handles all Authorize.Net and Firestore operations.
  Future<Map<String, dynamic>> createGooglePaySubscription({
    required String planId,
    required String paymentToken,
    required String firstName,
    required String email,
  }) async {
    try {
      isLoading.value = true;

      final userId = currentUserId;
      if (userId == null) {
        return {'success': false, 'error': 'Please log in to continue.'};
      }

      final token = await getAuthToken();
      if (token == null || token.isEmpty) {
        return {'success': false, 'error': 'Please log in again to continue.'};
      }

      // Base64 encode the payment token (same as web app)
      final base64Token = base64Encode(utf8.encode(paymentToken));

      final payload = {
        "planId": planId,
        "customer": {
          "firstName": firstName,
          "lastName": "",
          "email": email,
          "userId": userId,
        },
        "digitalPaymentProvider": "google_pay",
        "digitalPaymentProviderToken": base64Token,
      };

      log('Creating Google Pay subscription');

      final response = await http.post(
        Uri.parse(Environment.subscriptionApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-test-key': '5E7EA43FB89465BD58ED32284E2A6',
        },
        body: json.encode(payload),
      );

      log('Google Pay subscription response: ${response.statusCode}');

      return _handleSubscriptionResponse(response);
    } catch (e) {
      log('Error creating Google Pay subscription: $e');
      return {'success': false, 'error': _parseErrorMessage(e.toString())};
    } finally {
      isLoading.value = false;
    }
  }

  /// Create subscription with Apple Pay
  ///
  /// Follows the same pattern as the web app's handleApplePayPaymentCallback.
  /// The Firebase function handles all Authorize.Net and Firestore operations.
  Future<Map<String, dynamic>> createApplePaySubscription({
    required String planId,
    required Map<String, dynamic> paymentData,
    required String firstName,
    required String email,
  }) async {
    try {
      isLoading.value = true;

      final userId = currentUserId;
      if (userId == null) {
        return {'success': false, 'error': 'Please log in to continue.'};
      }

      final token = await getAuthToken();
      if (token == null || token.isEmpty) {
        return {'success': false, 'error': 'Please log in again to continue.'};
      }

      // Base64 encode the payment data JSON (same as web app)
      // Web app does: window.btoa(JSON.stringify(event.payment.token.paymentData))
      final jsonPaymentData = json.encode(paymentData);
      final base64Token = base64Encode(utf8.encode(jsonPaymentData));

      log('Apple Pay - Original paymentData: $paymentData');
      log('Apple Pay - JSON encoded: $jsonPaymentData');
      log('Apple Pay - Base64 token length: ${base64Token.length}');
      log('Apple Pay - Base64 token (first 100 chars): ${base64Token.substring(0, base64Token.length > 100 ? 100 : base64Token.length)}...');

      final payload = {
        "planId": planId,
        "customer": {
          "firstName": firstName,
          "email": email,
          "userId": userId,
        },
        "digitalPaymentProvider": "apple_pay",
        "digitalPaymentProviderToken": base64Token,
      };

      log('Creating Apple Pay subscription');

      final response = await http.post(
        Uri.parse(Environment.subscriptionApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(payload),
      );

      log('Apple Pay subscription response: ${response.statusCode}');

      return _handleSubscriptionResponse(response);
    } catch (e) {
      log('Error creating Apple Pay subscription: $e');
      return {'success': false, 'error': _parseErrorMessage(e.toString())};
    } finally {
      isLoading.value = false;
    }
  }

  /// Validate Apple Pay merchant session
  ///
  /// This is called during the Apple Pay payment flow to validate the merchant.
  /// The Firebase function handles the secure communication with Apple.
  Future<Map<String, dynamic>?> validateAppleMerchant({
    required String validationURL,
  }) async {
    try {
      final token = await getAuthToken();
      if (token == null || token.isEmpty) {
        log('Error: No auth token for Apple merchant validation');
        return null;
      }

      final payload = {
        "validationURL": validationURL,
        "origin": "https://swappinnumbersacademy.com", // Production domain
      };

      log('Validating Apple merchant');

      final response = await http.post(
        Uri.parse(Environment.validateAppleMerchantApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        log('Apple merchant validation failed: ${response.body}');
        return null;
      }
    } catch (e) {
      log('Error validating Apple merchant: $e');
      return null;
    }
  }

  /// Cancel subscription
  ///
  /// Calls the Firebase function to cancel the subscription.
  /// The Firebase function handles:
  /// - Cancelling with Authorize.Net
  /// - Updating the user's Firestore document
  Future<Map<String, dynamic>> cancelSubscription() async {
    try {
      isLoading.value = true;

      final userId = currentUserId;
      if (userId == null) {
        return {'success': false, 'error': 'Please log in to continue.'};
      }

      final token = await getAuthToken();
      if (token == null || token.isEmpty) {
        return {'success': false, 'error': 'Please log in again to continue.'};
      }

      final payload = {"userId": userId};

      log('Cancelling subscription for user: $userId');

      print('Cancel subscription payload: $payload');

      final response = await http.post(
        Uri.parse(Environment.cancelSubscriptionApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-test-key': '5E7EA43FB89465BD58ED32284E2A6'
        },
        body: json.encode(payload),
      );

      log('Cancel subscription response: ${response.statusCode} - ${response.body}');

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Subscription cancelled successfully');
        return {
          'success': true,
          'message': responseData['message'],
          'currentPeriodEnd': responseData['currentPeriodEnd'],
          'remainingDays': responseData['remainingDays'],
        };
      } else {
        String errorMessage =
            responseData['error'] ?? 'Failed to cancel subscription';

        // Handle specific error cases
        if (errorMessage.contains('Apple Pay')) {
          errorMessage =
              'Apple Pay subscriptions cannot be cancelled from the app.';
        } else if (errorMessage.contains('already cancelled')) {
          errorMessage = 'Your subscription is already cancelled.';
        }

        Get.snackbar('Error', errorMessage);
        return {'success': false, 'error': errorMessage};
      }
    } catch (e) {
      log('Error cancelling subscription: $e');
      String errorMessage = 'Failed to cancel subscription. Please try again.';
      Get.snackbar('Error', errorMessage);
      return {'success': false, 'error': errorMessage};
    } finally {
      isLoading.value = false;
    }
  }

  /// Check subscription status
  ///
  /// Calls the Firebase function to check subscription status with Authorize.Net.
  Future<String?> checkSubscriptionStatus(String subscriptionId) async {
    try {
      final token = await getAuthToken();
      if (token == null || token.isEmpty) {
        return null;
      }

      final payload = {"subscriptionId": subscriptionId};

      final response = await http.post(
        Uri.parse(Environment.checkSubscriptionApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'x-test-key': '5E7EA43FB89465BD58ED32284E2A6'
        },
        body: json.encode(payload),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData['status'];
      } else {
        log('Failed to check subscription status: ${response.body}');
        return null;
      }
    } catch (e) {
      log('Error checking subscription status: $e');
      return null;
    }
  }

  /// Handle subscription API response
  Map<String, dynamic> _handleSubscriptionResponse(http.Response response) {
    final responseData = json.decode(response.body);

    if (response.statusCode == 200) {
      if (responseData['subscriptionId'] != null) {
        Get.snackbar(
            'Success', 'Your subscription has been activated successfully!');
        return {
          'success': true,
          'subscriptionId': responseData['subscriptionId'],
          'message': responseData['message'],
        };
      } else {
        return {
          'success': false,
          'error': 'Unable to create subscription. Please try again.'
        };
      }
    } else {
      String errorMessage = _parseApiError(responseData);
      Get.snackbar('Subscription Error', errorMessage);
      return {'success': false, 'error': errorMessage};
    }
  }

  /// Parse error from API response
  String _parseApiError(Map<String, dynamic> responseData) {
    String errorMessage = 'Unable to create subscription. Please try again.';

    if (responseData['error'] != null) {
      String apiError = responseData['error'];

      if (apiError.contains('already has an active subscription')) {
        errorMessage = 'You already have an active subscription.';
      } else if (apiError.contains('duplicate') ||
          apiError.contains('Duplicate')) {
        errorMessage =
            'You already have an active subscription. Please contact support if you need to cancel your subscription.';
      } else if (apiError.contains('Invalid') || apiError.contains('invalid')) {
        errorMessage = 'Please check your payment information and try again.';
      } else if (apiError.contains('Authentication') ||
          apiError.contains('auth')) {
        errorMessage = 'Please log in again to continue.';
      } else if (apiError.contains('declined') ||
          apiError.contains('Declined')) {
        errorMessage =
            'Your payment was declined. Please try a different payment method.';
      } else if (apiError.contains('Missing')) {
        errorMessage = 'Your session has expired. Please log in again.';
      } else {
        // Use the actual error message if it's user-friendly enough
        errorMessage = apiError.length < 100
            ? apiError
            : 'Unable to process subscription. Please try again.';
      }
    }

    return errorMessage;
  }

  /// Parse error message from exception
  String _parseErrorMessage(String error) {
    String errorMessage = error.replaceAll('Exception: ', '');

    if (errorMessage.contains('SocketException') ||
        errorMessage.contains('network')) {
      return 'Network error. Please check your connection and try again.';
    }

    if (errorMessage.contains('timeout') || errorMessage.contains('Timeout')) {
      return 'Request timed out. Please try again.';
    }

    return errorMessage.length < 100
        ? errorMessage
        : 'An unexpected error occurred. Please try again.';
  }
}
