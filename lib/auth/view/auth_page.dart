import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auth/controller/auth_controller.dart';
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
        
        // Verify the token is still valid
        await user.getIdToken(true);
        
        // Check if user exists in Firestore
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
            
        // If user doesn't exist in Firestore, force sign out
        if (!userDoc.exists) {
          log('User exists in auth but not in Firestore, signing out');
          await FirebaseAuth.instance.signOut();
        }
        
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
                  }
                } catch (e) {
                  log('Error reloading user data: $e');
                }
              });

              log('User is signed in with UID: ${user?.uid}');
              log('User email: ${user?.email}');

              if (user != null && user.email == 'admin@admin.com') {
                return const AdminNavBar();
              } else if (user != null) {
                return const CustomNavBar();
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
