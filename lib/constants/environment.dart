class Environment {
  // Firebase Functions API Configuration
  // All payment processing is handled securely by Firebase Functions
  // static const String apiBaseUrl =
  //     "http://127.0.0.1:5002/swappin-numbers-app/us-central1/api";
  static const String apiBaseUrl = "https://api-xmoaqn3sna-uc.a.run.app";
  static const String subscriptionApiUrl = "$apiBaseUrl/create-subscription";
  static const String cancelSubscriptionApiUrl =
      "$apiBaseUrl/cancel-subscription";
  static const String validateAppleMerchantApiUrl =
      "$apiBaseUrl/validate-apple-merchant";
  static const String checkSubscriptionApiUrl = "$apiBaseUrl/check";

  // Google Pay Configuration (safe to expose - public merchant info)
  static const String googlePayMerchantId = "12345678901234567890";
  static const String googlePayMerchantName = "Swappin Numbers Academy";

  // Apple Pay Configuration (safe to expose - public merchant identifier)
  static const String applePayMerchantId = "merchant.com.swappinnumbers";

  // Firebase Configuration (from existing firebase_options.dart)
  static const String firebaseProjectId = "swappin-numbers-app";
  static const String firebaseStorageBucket = "swappin-numbers-app.appspot.com";

  // Development flags
  static const bool isDevelopment = true;
  static const bool enableLogging = true;

  // Environment-specific settings
  static String get environment => isDevelopment ? 'development' : 'production';

  // Helper method to check if we're in development
  static bool get isDebugMode => isDevelopment;
}
