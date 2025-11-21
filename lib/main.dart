import 'dart:developer';
import 'package:app_links/app_links.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/admin/controllers/admin_controller.dart';
import 'package:swappin_numbers/auditorium/controller/auditorium_controller.dart';
import 'package:swappin_numbers/auth/controller/auth_controller.dart';
import 'package:swappin_numbers/auth/view/auth_page.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/common/user_activity_service.dart';
import 'package:swappin_numbers/frat_houuse/controller/frat_house_controller.dart';
import 'package:swappin_numbers/frat_houuse/controller/moderation_controller.dart';
import 'package:swappin_numbers/profile/controller/profile_controller.dart';
import 'package:swappin_numbers/stripe/controller/subscription_controller.dart';
import 'package:swappin_numbers/referal/controller/referral_controller.dart';
import 'package:swappin_numbers/profile/view/account_deletion_screen.dart';
import 'package:swappin_numbers/profile/view/blocked_users_screen.dart';
import 'package:swappin_numbers/profile/view/support_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swappin_numbers/admin/admin_content_management_screen.dart';
import 'package:swappin_numbers/admin/edit_book_screen.dart';
import 'package:swappin_numbers/admin/edit_course_screen.dart';
import 'package:swappin_numbers/admin/admin_disputes_screen.dart';
import 'package:swappin_numbers/dean_office/view/user_disputes_screen.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:swappin_numbers/referal/view/deep_linking/deep_link_handler.dart';
import 'package:swappin_numbers/stripe/digital_wallet.dart';
import 'ai_buddy/controller/chat_controller.dart';
import 'dean_office/controller/ocr_controller.dart';
import 'referal/view/deep_linking/deep_linking_service.dart';
import 'referal/view/deep_linking/deep_linking_test.dart';
import 'auth/services/recaptcha_service.dart';

// App theme colors
class AppColors {
  static const Color primary = Color(0xFF1976D2); // Blue
  static const Color accent = Color(0xFF42A5F5); // Light Blue
  static const Color secondary = Color(0xFF2196F3); // Blue
  static const Color background = Colors.white;
  static const Color error = Colors.red;
  static const Color text = Colors.black87;
  static const Color textLight = Colors.black54;
}

// Configure Firebase Auth to not persist user sessions across app restarts
Future<void> _configureFirebaseAuth() async {
  try {
    // Force signout any existing user on app start
    if (FirebaseAuth.instance.currentUser != null) {
      log('Found existing user on app start, ensuring token is valid');
      final User currentUser = FirebaseAuth.instance.currentUser!;

      try {
        // Force reload user to get fresh data
        await currentUser.reload();
        log('User reloaded on app start: ${currentUser.uid}');

        // Try to refresh the token to check if it's valid
        await currentUser.getIdToken(true);

        // Verify user exists in Firestore
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();

        if (!userDoc.exists) {
          log('User not found in database, signing out: ${currentUser.uid}');
          await FirebaseAuth.instance.signOut();
        } else {
          log('Valid user found at app start: ${currentUser.uid}');
        }
      } catch (e) {
        // If token refresh fails, sign out
        log('Token refresh failed, signing out: $e');
        await FirebaseAuth.instance.signOut();
      }
    }
  } catch (e) {
    log('Error configuring Firebase Auth: $e');
  }
}

// Configure WebView to prevent cache directory issues
Future<void> _configureWebView() async {
  try {
    if (Platform.isAndroid) {
      // Try multiple cache directory approaches
      final List<Future<Directory>> directoryFutures = [
        getApplicationDocumentsDirectory(),
        getTemporaryDirectory(),
        getApplicationSupportDirectory(),
      ];

      for (final dirFuture in directoryFutures) {
        try {
          final Directory appDir = await dirFuture;
          final Directory webViewCacheDir =
              Directory('${appDir.path}/cache/WebView');

          // Ensure the WebView cache directory exists
          if (!await webViewCacheDir.exists()) {
            await webViewCacheDir.create(recursive: true);
            log('Created WebView cache directory: ${webViewCacheDir.path}');
          }

          // If we successfully created one, break
          break;
        } catch (e) {
          log('Failed to create WebView cache in directory: $e');
          continue; // Try next directory
        }
      }

      // Alternative approach: Try to create the cache directory in the specific location
      try {
        final Directory specificCacheDir =
            Directory('/data/data/com.swappin.numbers/cache/WebView');
        if (!await specificCacheDir.exists()) {
          await specificCacheDir.create(recursive: true);
          log('Created specific WebView cache directory: ${specificCacheDir.path}');
        }
      } catch (e) {
        log('Could not create specific cache directory: $e');
      }
    }
  } catch (e) {
    log('Error configuring WebView: $e');
    // Continue without WebView configuration if it fails
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  
  // Initialize Firebase App Check for reCAPTCHA and security
  await RecaptchaService.initializeAppCheck();
  
  // 🔍 Verify which Firebase project + app is actually loaded
  final options = Firebase.app().options;

  log('🔥 Firebase Debug Info 🔥');
  log('Project ID: ${options.projectId}');
  log('App ID: ${options.appId}');
  log('API Key: ${options.apiKey}');
  log('Messaging Sender ID: ${options.messagingSenderId}');
  log('Storage Bucket: ${options.storageBucket}');
  
  // Enable app verification with reCAPTCHA protection
  // Firebase automatically handles reCAPTCHA verification when needed
  // For production, ensure appVerificationDisabledForTesting is false (default)
  
  // Configure Firebase Auth settings
  await _configureFirebaseAuth();

  // Configure WebView to prevent cache directory issues
  await _configureWebView();

  Get.put(PostsContoller());
  Get.put(AuditoriumController());
  Get.put(AdminController());
  Get.put(ProfileController());
  Get.put(AuthController());
  Get.put(ModerationController());
  Get.put(OCRController());
  Get.put(ChatController());
  Get.put(SubscriptionController());
  Get.put(ReferralController());
  Get.put(UserActivityService());
  Get.put(DeepLinkingService());
  log('🚀 [MAIN] All services initialized, including DeepLinkingService');

  await AppData.shared.loadFromSharedPreferences();
  log('🚀 [MAIN] App data loaded from SharedPreferences');

  log('🚀 [MAIN] Starting Flutter app...');

  try {
    await DigitalWalletService().initialize();
    print('Digital wallet service initialized');
  } catch (e) {
    print('Failed to initialize digital wallet service: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AppLinks appLinks;

  @override
  void initState() {
    super.initState();
    _initializeAppLinks();
  }

  Future<void> _initializeAppLinks() async {
    try {
      appLinks = AppLinks();
      // Initialize the stream listener only after AppLinks is properly initialized
      await Future.delayed(const Duration(
          milliseconds: 100)); // Small delay to ensure proper initialization

      if (!mounted) return;

      appLinks.uriLinkStream.listen(
        (uri) async {
          print('🔗 [MAIN] URI: $uri');
          await deepLinkHandler(uri);
        },
        onError: (err) {
          print('🔗 [MAIN] AppLinks Error: $err');
        },
      );

      log('🚀 [MAIN] AppLinks initialized successfully');
    } catch (e) {
      print('🔗 [MAIN] Error initializing AppLinks: $e');
      // Handle the error gracefully - maybe show a snackbar or retry initialization
    }
  }

  @override
  void dispose() {
    // Clean up any resources if needed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Swappin Numbers',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            primaryColor: AppColors.primary,
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              secondary: AppColors.secondary,
              error: AppColors.error,
            ),
            scaffoldBackgroundColor: AppColors.background,
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.text,
              elevation: 0,
              scrolledUnderElevation: 0,
              iconTheme: IconThemeData(
                color: AppColors.text,
              ),
            ),
            buttonTheme: const ButtonThemeData(
              buttonColor: AppColors.primary,
              textTheme: ButtonTextTheme.primary,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
            ),
            useMaterial3: true,
          ),
          debugShowCheckedModeBanner: false,
          initialRoute: '/',
          getPages: [
            GetPage(name: '/', page: () => const AuthPage()),
            GetPage(
                name: '/blocked-users', page: () => const BlockedUsersScreen()),
            GetPage(
                name: '/account-deletion',
                page: () => const AccountDeletionScreen()),
            GetPage(name: '/support', page: () => const SupportScreen()),
            GetPage(
                name: '/admin/content-management',
                page: () => const AdminContentManagementScreen()),
            GetPage(
                name: '/admin/edit-book', page: () => const EditBookScreen()),
            GetPage(
                name: '/admin/edit-course',
                page: () => const EditCourseScreen()),
            GetPage(
                name: '/admin/disputes',
                page: () => const AdminDisputesScreen()),
            GetPage(name: '/user/disputes', page: () => UserDisputesScreen()),
            GetPage(
                name: '/deep-link-test',
                page: () => const DeepLinkTestScreen()),
          ],
          home: const AuthPage(),
        );
      },
    );
  }
}
