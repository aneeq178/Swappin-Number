import 'package:shared_preferences/shared_preferences.dart';

Future<void> deferredDeepLinkHandler(String uid, bool isLoggedIn) async {
  // Deferred Deep Linking handlers
  try {
    print('Storing deferred deep link: $uid');

    final prefs = await SharedPreferences.getInstance();

    if (uid.startsWith("referral:")) {
      // Extract referral code and store it
      String referralCode = uid.replaceFirst("referral:", "");
      await prefs.setString('deferred_referral_code', referralCode);
      print('Stored deferred referral code: $referralCode');
    } else {
      // Ignore non-referral deferred links
      print('Deferred link ignored - only referral links are supported: $uid');
      return;
    }

    // Store general deferred link info
    await prefs.setString('deferred_deep_link', uid);
    await prefs.setBool('has_deferred_link', true);
  } catch (e) {
    print('Error storing deferred deep link: $e');
  }
}

// Function to process deferred links after user logs in
Future<void> processDeferredDeepLinks() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    bool hasDeferred = prefs.getBool('has_deferred_link') ?? false;

    if (hasDeferred) {
      String? referralCode = prefs.getString('deferred_referral_code');

      if (referralCode != null) {
        print('Processing deferred referral code: $referralCode');
        // Process the referral code now that user is logged in
        await prefs.setString('pending_referral_code', referralCode);

        // Clear deferred links after processing
        await clearDeferredDeepLinks();
      }
    }
  } catch (e) {
    print('Error processing deferred deep links: $e');
  }
}

// Function to clear deferred deep links
Future<void> clearDeferredDeepLinks() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('deferred_referral_code');
    await prefs.remove('deferred_deep_link');
    await prefs.remove('has_deferred_link');
    print('Cleared all deferred deep links');
  } catch (e) {
    print('Error clearing deferred deep links: $e');
  }
}
