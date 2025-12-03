import 'dart:convert';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../constants/environment.dart';

class SubscriptionController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var isLoading = false.obs;
  var availablePlans = <Map<String, dynamic>>[].obs;

  // Environment variables from configuration
  final String authorizeNetApiKey = Environment.authorizeNetApiKey;
  final String authorizeNetClientKey = Environment.authorizeNetClientKey;
  final String subscriptionApiUrl = Environment.subscriptionApiUrl;
  final String authorizeNetUrl = Environment.authorizeNetUrl;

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

  /// Fetch available plans from Firebase
  Future<void> fetchPlans() async {
    try {
      isLoading.value = true;
      QuerySnapshot snapshot = await _firestore.collection('plans').get();

      availablePlans.value = snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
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
  String? findPlanId({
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
          return plan['id'];
        }
      }
      return null;
    } catch (e) {
      log('Error finding plan: $e');
      return null;
    }
  }

  /// Step 1: Create payment token with Authorize.Net (Card Payment)
  Future<Map<String, dynamic>?> createPaymentToken({
    required String cardNumber,
    required String expirationDate,
    required String cardCode,
  }) async {
    try {
      isLoading.value = true;

      final tokenId = DateTime.now().millisecondsSinceEpoch.toString();

      final payload = {
        "securePaymentContainerRequest": {
          "merchantAuthentication": {
            "name": authorizeNetApiKey,
            "clientKey": authorizeNetClientKey,
          },
          "data": {
            "type": "TOKEN",
            "id": tokenId,
            "token": {
              "cardNumber": cardNumber,
              "expirationDate": expirationDate,
              "cardCode": cardCode,
            }
          }
        }
      };

      log('Creating payment token with payload: ${json.encode(payload)}');

      final response = await http.post(
        Uri.parse(authorizeNetUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode(payload),
      );

      log('Payment token response: ${response.statusCode} - ${response.body}');

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        if (responseData['messages']['resultCode'] == 'Ok') {
          return responseData['opaqueData'];
        } else {
          String errorMessage = 'Unable to process payment. Please check your card details and try again.';
          if (responseData['messages'] != null &&
              responseData['messages']['message'] != null &&
              responseData['messages']['message'] is List &&
              responseData['messages']['message'].isNotEmpty) {
            String apiError = responseData['messages']['message'][0]['text'] ?? '';
            errorMessage = _parseCardErrorMessage(apiError);
          }
          throw Exception(errorMessage);
        }
      } else {
        String errorMessage = _parseResponseError(responseData);
        throw Exception(errorMessage);
      }
    } catch (e) {
      log('Error creating payment token: $e');
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      Get.snackbar('Payment Error', errorMessage);
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// NEW: Create subscription using digital wallet - UPDATED to match web implementation
  Future<String?> createDigitalWalletSubscription({
    required String planId,
    required String digitalPaymentProvider,
    required String digitalPaymentProviderToken,
    required String firstName,
    required String lastName,
    required String email,
  }) async {
    try {
      isLoading.value = true;

      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('Please log in to continue.');
      }

      // Get authentication token
      final token = await getAuthToken();
      if (token == null || token.isEmpty) {
        throw Exception('Please log in again to continue.');
      }

      // Build payload to match web implementation
      final payload = {
        "planId": planId,
        "customer": {
          "firstName": firstName,
          "lastName": lastName.isNotEmpty ? lastName : "",
          "email": email,
          "userId": userId,
        },
        "digitalPaymentProvider": digitalPaymentProvider,
        "digitalPaymentProviderToken": digitalPaymentProviderToken,
      };

      log('Creating digital wallet subscription with payload: ${json.encode(payload)}');

      final response = await http.post(
        Uri.parse(subscriptionApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(payload),
      );

      log('Subscription response: ${response.statusCode} - ${response.body}');

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        if (responseData['subscriptionId'] != null) {
          return responseData['subscriptionId'];
        } else {
          throw Exception(responseData['error'] ?? 'Unable to create subscription. Please try again.');
        }
      } else {
        String errorMessage = _parseSubscriptionError(responseData);
        throw Exception(errorMessage);
      }
    } catch (e) {
      log('Error creating digital wallet subscription: $e');
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      Get.snackbar('Subscription Error', errorMessage);
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Step 2: Create subscription using the payment token (Card Payment)
  Future<String?> createSubscription({
    required String planId,
    required Map<String, dynamic> opaqueData,
    required String firstName,
    required String lastName,
    required String email,
  }) async {
    try {
      isLoading.value = true;

      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('Please log in to continue.');
      }

      final token = await getAuthToken();
      if (token == null || token.isEmpty) {
        throw Exception('Please log in again to continue.');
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

      log('Creating subscription with payload: ${json.encode(payload)}');

      final response = await http.post(
        Uri.parse(subscriptionApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(payload),
      );

      log('Subscription response: ${response.statusCode} - ${response.body}');

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        if (responseData['subscriptionId'] != null) {
          return responseData['subscriptionId'];
        } else {
          throw Exception('Unable to create subscription. Please try again.');
        }
      } else {
        String errorMessage = _parseSubscriptionError(responseData);
        throw Exception(errorMessage);
      }
    } catch (e) {
      log('Error creating subscription: $e');
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      Get.snackbar('Subscription Error', errorMessage);
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Update user document with subscription information
  Future<bool> updateUserSubscription({
    required String subscriptionId,
    required String planId,
    required String subscriptionType,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('Please log in to continue.');
      }

      final now = DateTime.now();

      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) {
        throw Exception('User document not found.');
      }

      final userData = userDoc.data() as Map<String, dynamic>;
      final referredBy = userData['referredBy'] as String?;

      await _firestore.collection('users').doc(userId).update({
        'subscriptionId': subscriptionId,
        'subscriptionType': subscriptionType,
        'subscriptionStart': now.toIso8601String(),
        'planId': planId,
        'isSubscribedWithCourses': true,
        'isSubscribed': true,
        'autoRenew': true,
        'subscriptionStatus': 'ACTIVE',
      });

      if (referredBy != null && referredBy.isNotEmpty) {
        log('Found referrer ID: $referredBy');

        final referrerDoc = await _firestore.collection('users').doc(referredBy).get();
        if (referrerDoc.exists) {
          List<String> currentReferrals = List<String>.from(referrerDoc.data()?['referrals'] ?? []);

          if (!currentReferrals.contains(userId)) {
            currentReferrals.add(userId);

            await _firestore.collection('users').doc(referredBy).update({
              'referrals': currentReferrals,
            });

            log('Updated referrer document with new referral: $userId');
          }
        } else {
          log('Referrer document not found for ID: $referredBy');
        }
      }

      log('User subscription updated successfully');
      return true;
    } catch (e) {
      log('Error updating user subscription: $e');
      Get.snackbar('Error', 'Unable to complete subscription. Please try again.');
      return false;
    }
  }

  /// Complete subscription process (Card Payment)
  Future<bool> processSubscription({
    required String cardNumber,
    required String expirationDate,
    required String cardCode,
    required String firstName,
    required String lastName,
    required String email,
    required String description,
    required int intervalLength,
    required String intervalUnits,
    required double price,
    required int totalOccurrences,
  }) async {
    try {
      final planId = findPlanId(
        description: description,
        intervalLength: intervalLength,
        intervalUnits: intervalUnits,
        price: price,
        totalOccurrences: totalOccurrences,
      );

      if (planId == null) {
        Get.snackbar('Error', 'Selected plan is not available. Please try again or contact support.');
        return false;
      }

      final opaqueData = await createPaymentToken(
        cardNumber: cardNumber,
        expirationDate: expirationDate,
        cardCode: cardCode,
      );

      if (opaqueData == null) {
        return false;
      }

      final subscriptionId = await createSubscription(
        planId: planId,
        opaqueData: opaqueData,
        firstName: firstName,
        lastName: lastName,
        email: email,
      );

      if (subscriptionId == null) {
        return false;
      }

      final updateSuccess = await updateUserSubscription(
        subscriptionId: subscriptionId,
        planId: planId,
        subscriptionType: description,
      );

      if (updateSuccess) {
        Get.snackbar('Success', 'Your subscription has been activated successfully!');
        return true;
      } else {
        return false;
      }
    } catch (e) {
      log('Error processing subscription: $e');
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      Get.snackbar('Subscription Error', errorMessage);
      return false;
    }
  }

  /// NEW: Complete subscription process (Digital Wallet Payment) - UPDATED
  Future<bool> processDigitalWalletSubscription({
    required String digitalPaymentProvider,
    required String digitalPaymentProviderToken,
    required String firstName,
    required String lastName,
    required String email,
    required String description,
    required int intervalLength,
    required String intervalUnits,
    required double price,
    required int totalOccurrences,
  }) async {
    try {
      final planId = findPlanId(
        description: description,
        intervalLength: intervalLength,
        intervalUnits: intervalUnits,
        price: price,
        totalOccurrences: totalOccurrences,
      );

      if (planId == null) {
        Get.snackbar('Error', 'Selected plan is not available. Please try again or contact support.');
        return false;
      }

      // Create subscription with digital wallet token
      final subscriptionId = await createDigitalWalletSubscription(
        planId: planId,
        digitalPaymentProvider: digitalPaymentProvider,
        digitalPaymentProviderToken: digitalPaymentProviderToken,
        firstName: firstName,
        lastName: lastName,
        email: email,
      );

      if (subscriptionId == null) {
        return false;
      }

      final updateSuccess = await updateUserSubscription(
        subscriptionId: subscriptionId,
        planId: planId,
        subscriptionType: description,
      );

      if (updateSuccess) {
        Get.snackbar('Success', 'Your subscription has been activated successfully!');
        return true;
      } else {
        return false;
      }
    } catch (e) {
      log('Error processing digital wallet subscription: $e');
      String errorMessage = e.toString().replaceAll('Exception: ', '');
      Get.snackbar('Subscription Error', errorMessage);
      return false;
    }
  }

  /// Helper method to parse card error messages
  String _parseCardErrorMessage(String apiError) {
    if (apiError.contains('card number') || apiError.contains('Card')) {
      return 'Please check your card number and try again.';
    } else if (apiError.contains('expiration') || apiError.contains('Expiration')) {
      return 'Please check your card expiration date and try again.';
    } else if (apiError.contains('CVV') || apiError.contains('cvv')) {
      return 'Please check your CVV and try again.';
    } else if (apiError.contains('declined') || apiError.contains('Declined')) {
      return 'Your card was declined. Please try a different card.';
    } else if (apiError.contains('duplicate') || apiError.contains('Duplicate')) {
      return 'You already have an active subscription. Please contact support if you need to cancel your subscription.';
    }
    return 'Unable to process payment. Please try again.';
  }

  /// Helper method to parse response errors
  String _parseResponseError(Map<String, dynamic> responseData) {
    String errorMessage = 'Unable to process payment. Please try again.';

    if (responseData['error'] != null) {
      String apiError = responseData['error'];
      if (apiError.contains('card') || apiError.contains('Card')) {
        errorMessage = 'Please check your card details and try again.';
      } else if (apiError.contains('network') || apiError.contains('connection')) {
        errorMessage = 'Network error. Please check your connection and try again.';
      }
    } else if (responseData['messages'] != null) {
      final messages = responseData['messages'];
      if (messages['message'] != null && messages['message'] is List && messages['message'].isNotEmpty) {
        String apiError = messages['message'][0]['text'] ?? '';
        errorMessage = _parseCardErrorMessage(apiError);
      }
    }

    return errorMessage;
  }

  /// Helper method to parse subscription errors
  String _parseSubscriptionError(Map<String, dynamic> responseData) {
    String errorMessage = 'Unable to create subscription. Please try again.';

    if (responseData['error'] != null) {
      String apiError = responseData['error'];
      if (apiError.contains('already has an active subscription')) {
        errorMessage = 'You already have an active subscription.';
      } else if (apiError.contains('duplicate') || apiError.contains('Duplicate')) {
        errorMessage = 'You already have an active subscription. Please contact support if you need to cancel your subscription.';
      } else if (apiError.contains('Invalid') || apiError.contains('invalid')) {
        errorMessage = 'Please check your payment information and try again.';
      } else if (apiError.contains('Authentication') || apiError.contains('auth')) {
        errorMessage = 'Please log in again to continue.';
      }
    }

    return errorMessage;
  }
}