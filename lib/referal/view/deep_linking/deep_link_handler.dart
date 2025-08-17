import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'deferred_deep_linking.dart';

Future<void> deepLinkHandler(Uri uri) async {
  try {
    print('Deep link received: ${uri.toString()}');

    String uriString = uri.toString();
    String identifier = "";
    String referralCode = "";

    // Only handle referral links - ignore all other deep links
    if (uriString.toLowerCase().contains('referral')) {
      // Check if this is a valid swappingnumbersacademy.com referral link
      if (uri.host.toLowerCase() == 'https://swappingnumbersacademy.com' ||
          uri.host.toLowerCase() == 'https://swappingnumbersacademy.com') {
        List<String> pathSegments = uri.pathSegments;

        if (pathSegments.isNotEmpty &&
            pathSegments[0].toLowerCase() == 'referral') {
          if (pathSegments.length > 1) {
            identifier = "referral";
            referralCode = pathSegments[1];
            print('Referral code extracted: $referralCode');
          }
        }
      }
      // Handle custom scheme referral links (swappinnumbers://referral/code)
      else if (uri.scheme.toLowerCase() == 'swappinnumbers') {
        List<String> pathSegments = uri.pathSegments;

        if (pathSegments.isNotEmpty &&
            pathSegments[0].toLowerCase() == 'referral') {
          if (pathSegments.length > 1) {
            identifier = "referral";
            referralCode = pathSegments[1];
            print('Referral code extracted from custom scheme: $referralCode');
          }
        }
      }
    } else {
      // Ignore all non-referral links
      print('Deep link ignored - not a referral link: $uriString');
      return;
    }

    // Process the deep link based on identifier
    await _processDeepLink(identifier, referralCode, uri);
  } catch (e) {
    print('Error handling deep link: $e');
  }
}

Future<void> _processDeepLink(String identifier, String code, Uri uri) async {
  switch (identifier) {
    case "referral":
      await _handleReferralLink(code);
      break;
    default:
      print(
          'Deep link ignored - only referral links are supported: $identifier');
  }
}

Future<void> _handleReferralLink(String referralCode) async {
  try {
    print('Processing referral code: $referralCode');

    // Check if user is logged in using Firebase Auth
    bool isLoggedIn = FirebaseAuth.instance.currentUser != null;

    if (isLoggedIn) {
      // Store referral code in SharedPreferences for now
      // You can implement the actual referral processing logic later
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pending_referral_code', referralCode);

      // Show success message
      Get.snackbar(
        'Referral Code Received',
        'Referral code $referralCode has been saved!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      // Store referral code for deferred processing
      await deferredDeepLinkHandler("referral:$referralCode", false);

      // Navigate to auth page with referral info
      Get.toNamed('/', parameters: {'referral': referralCode});
    }
  } catch (e) {
    print('Error processing referral link: $e');
    Get.snackbar(
      'Error',
      'Failed to process referral code',
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }
}
