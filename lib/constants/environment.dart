class Environment {
  // Authorize.Net API Configuration
  static const String authorizeNetApiKey = "4mNjzz97BQu";
  static const String authorizeNetClientKey = "8djK6RWMagJd5t3s2hhVfp29vUG2yk2A5kF6Uu8n753p6Es36Sbv2LteMk47Yb5c";
  static const String authorizeNetUrl = "https://api2.authorize.net/xml/v1/request.api";
  
  // Subscription API Configuration
  static const String subscriptionApiUrl = "https://api-xmoaqn3sna-uc.a.run.app/create-subscription";
  
  // OpenAI API Configuration (existing)
  static const String openAiApiKey = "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";
  static const String openAiBaseUrl = "https://api.openai.com/v1";
  
  // Firebase Configuration (from existing firebase_options.dart)
  static const String firebaseProjectId = "swappin-numbers-app";
  static const String firebaseStorageBucket = "swappin-numbers-app.appspot.com";
  
  // API Base URLs
  static const String apiBaseUrl = "https://api-xmoaqn3sna-uc.a.run.app";
  
  // Development flags
  static const bool isDevelopment = true;
  static const bool enableLogging = true;
  
  // Environment-specific settings
  static String get environment => isDevelopment ? 'development' : 'production';
  
  // Helper method to check if we're in development
  static bool get isDebugMode => isDevelopment;
} 