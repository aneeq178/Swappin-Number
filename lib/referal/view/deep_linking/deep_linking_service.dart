import 'dart:developer';
import 'package:get/get.dart';
import 'deep_link_handler.dart';
import 'deferred_deep_linking.dart';

class DeepLinkingService extends GetxService {
  static DeepLinkingService get instance => Get.find<DeepLinkingService>();

  @override
  Future<void> onInit() async {
    super.onInit();
    log('Deep linking service initialized - manual testing mode');
  }

  // Method to process deferred links after user authentication
  Future<void> processDeferredLinks() async {
    try {
      await processDeferredDeepLinks();
      log('Processed deferred deep links');
    } catch (e) {
      log('Error processing deferred links: $e');
    }
  }

  // Method to manually handle a deep link URI (for testing)
  Future<void> handleTestDeepLink(String url) async {
    try {
      Uri uri = Uri.parse(url);
      log('Handling test deep link: $uri');
      await deepLinkHandler(uri);
    } catch (e) {
      log('Error handling test deep link: $e');
    }
  }
}
