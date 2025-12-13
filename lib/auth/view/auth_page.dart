import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auth/controller/auth_controller.dart';
import 'package:swappin_numbers/auth/view/combined_signup.dart';
import 'package:swappin_numbers/auth/view/post_signup_onboarding_screen.dart';
import 'package:swappin_numbers/common/admin_nav_bar.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/onboarding_screens/on_boarding.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> with WidgetsBindingObserver {
  final authController = Get.find<AuthController>();
  @override
  void initState() {
    super.initState();
    // Register for lifecycle events
    WidgetsBinding.instance.addObserver(this);
    // Ensure we have a fresh auth state when opening the app
    _refreshAuthState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // When app is resumed, refresh auth state
      log('App resumed, refreshing auth state');
      _refreshAuthState();
    }
  }

  Future<void> _refreshAuthState() async {
    log('Refreshing auth state on app start');

    // Get current user
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      try {
        // Force reload the user to ensure we have fresh data
        await user.reload();
        log('User reloaded: ${user.uid}');

        // Check for stale/abandoned registrations
        final isIncompleteRegistration =
            await authController.checkIncompleteRegistration();

        if (isIncompleteRegistration) {
          log('Found incomplete registration, user will be redirected or signed out');
          return;
        }

        // Check if the user has a proper email (not just phone auth)
        if (user.email == null || user.email!.isEmpty) {
          log('User has no email linked, likely incomplete signup');

          // Check if the user exists in Firestore with proper data
          final userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          if (!userDoc.exists ||
              (userDoc.exists &&
                  (userDoc.data()?['email'] == null ||
                      userDoc.data()?['email'] == ''))) {
            log('User document does not exist or incomplete in Firestore, redirecting to CombinedSignUpScreen');

            // If the user has not completed registration, redirect to CombinedSignUpScreen
            // We'll do this in the build method to avoid navigation during async operation
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Get.offAll(() => const CombinedSignUpScreen());
            });
            return;
          }
        }

        // Verify the token is still valid
        await user.getIdToken(true);

        // Force UI update
        if (mounted) setState(() {});
      } catch (e) {
        // If there's an error getting the token, sign the user out
        log('Error refreshing token, signing out: $e');
        await FirebaseAuth.instance.signOut();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.active) {
            if (snapshot.hasData) {
              final user = snapshot.data;

              // Force reload user data to ensure it's fresh
              Future.microtask(() async {
                try {
                  if (user != null) {
                    await user.reload();
                    log('User data refreshed on auth page build');

                    // Check if the user has email linked - if not, they need to complete account setup
                    if (user.email == null || user.email!.isEmpty) {
                      log('User authenticated but has no email, checking Firestore');

                      // Check if user exists in Firestore with complete data
                      final userDoc = await FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .get();

                      if (!userDoc.exists ||
                          (userDoc.exists &&
                              (userDoc.data()?['email'] == null ||
                                  userDoc.data()?['email'] == ''))) {
                        log('Detected user with incomplete registration, redirecting to CombinedSignUpScreen');
                        // User authenticated with phone but hasn't completed registration
                        var currentScreen = Get.currentRoute;
                        log('Current screen: $currentScreen');
                        if (currentScreen != '/CombinedSignUpScreen') {
                          Get.offAll(() => const CombinedSignUpScreen());
                        }
                        return;
                      }
                    }
                  }
                } catch (e) {
                  log('Error reloading user data: $e');
                }
              });

              log('User is signed in with UID: ${user?.uid}');
              log('User email: ${user?.email}');

              // Check for admin user first
              if (user != null &&
                  user.email != null &&
                  user.email == "admin@admin.com") {
                return const AdminNavBar();
              } else if (user != null) {
                // Only show main navigation if user has email linked or complete account
                if (user.email != null && user.email!.isNotEmpty) {
                  // Check if user has completed onboarding (has countryCode)
                  return FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .get(),
                    builder: (context, userSnapshot) {
                      if (userSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return Center(
                            child: CustomLoadingIndicator(size: 25.w));
                      }
                      if (userSnapshot.hasData && userSnapshot.data!.exists) {
                        final userData =
                            userSnapshot.data!.data() as Map<String, dynamic>?;
                        final countryCode = userData?['countryCode'];
                        // If countryCode is null or empty, redirect to onboarding
                        if (countryCode == null ||
                            countryCode.toString().isEmpty) {
                          log('User has not completed onboarding, redirecting to PostSignupOnboardingScreen');
                          return const PostSignupOnboardingScreen();
                        }
                      }
                      return const CustomNavBar();
                    },
                  );
                } else {
                  // Show loading while we check Firestore in the microtask
                  return Center(child: CustomLoadingIndicator(size: 25.w));
                }
              }
            } else {
              return const OnBoardingScreens();
            }
          }
          return Center(child: CustomLoadingIndicator(size: 25.w));
        },
      ),
    );
  }
}
