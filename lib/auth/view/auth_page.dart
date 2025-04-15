import 'dart:developer';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swappin_numbers/common/admin_nav_bar.dart';
import 'package:swappin_numbers/common/custom_loading_indicator.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/onboarding_screens/on_boarding.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.active) {
            if (snapshot.hasData) {
              final user = snapshot.data;

              print('User is signed in');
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
