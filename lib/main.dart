import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/admin/controllers/admin_controller.dart';
import 'package:swappin_numbers/auditorium/controller/auditorium_controller.dart';
import 'package:swappin_numbers/auth/controller/auth_controller.dart';
import 'package:swappin_numbers/auth/view/auth_page.dart';
import 'package:swappin_numbers/common/app_data.dart';
import 'package:swappin_numbers/frat_houuse/controller/frat_house_controller.dart';
import 'package:swappin_numbers/frat_houuse/controller/moderation_controller.dart';
import 'package:swappin_numbers/profile/controller/profile_controller.dart';
import 'package:swappin_numbers/profile/view/account_deletion_screen.dart';
import 'package:swappin_numbers/profile/view/blocked_users_screen.dart';
import 'package:swappin_numbers/profile/view/support_screen.dart';

// App theme colors
class AppColors {
  static const Color primary = Color(0xFF1976D2); // Blue
  static const Color accent = Color(0xFF42A5F5);  // Light Blue
  static const Color secondary = Color(0xFF2196F3); // Blue
  static const Color background = Colors.white;
  static const Color error = Colors.red;
  static const Color text = Colors.black87;
  static const Color textLight = Colors.black54;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  Get.put(PostsContoller());
  Get.put(AuditoriumController());
  Get.put(AdminController());
  Get.put(ProfileController());
  Get.put(AuthController());
  Get.put(ModerationController());

  await AppData.shared.loadFromSharedPreferences();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) {
        return GetMaterialApp(
            title: 'Flutter Demo',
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
              GetPage(name: '/blocked-users', page: () => const BlockedUsersScreen()),
              GetPage(name: '/account-deletion', page: () => const AccountDeletionScreen()),
              GetPage(name: '/support', page: () => const SupportScreen()),
            ],
            home: const AuthPage());
      },
    );
  }
}
