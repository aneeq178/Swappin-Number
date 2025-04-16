import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swappin_numbers/auth/view/create_new_acc.dart';
import 'package:swappin_numbers/auth/view/otp_screen.dart';
import 'package:swappin_numbers/common/nav_bar.dart';
import 'package:swappin_numbers/onboarding_screens/on_boarding.dart';

import '../../common/admin_nav_bar.dart';
import '../../common/custom_loading_indicator.dart';
import '../model/User_model.dart';

class AuthController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  var verificationId = ''.obs;
  var phoneCode = ''.obs;
  var phoneNumber = ''.obs;

  Widget wrongPassEmail(String erro) {
    return AlertDialog(
      icon: const Icon(Icons.error),
      content: Text(erro),
    );
  }

  void signUserUp(
      String email, String password, String name, BuildContext context) async {
    if (email.isEmpty || password.isEmpty) {
      print('empty email or pass');
      wrongPassEmail('Please Fill All Fields');
      return; // Exit function if fields are empty
    }

    // Email pattern validation
    bool isEmailValid =
        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
    if (!isEmailValid) {
      print('Invalid email format');
      wrongPassEmail('Invalid Email Format');
      return; // Exit function if email format is invalid
    }

    // Password length validation
    if (password.length < 6) {
      print('Password must be at least 6 characters long');
      wrongPassEmail('Password must be at least 6 characters long');
      return; // Exit function if password is too short
    }

    showDialog(
        context: context,
        builder: (context) {
          return Center(
            child: CustomLoadingIndicator(size: 25.w),
          );
        });

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      UserModel? userModel;
      userModel = UserModel(
        id: userCredential.user!.uid,
        name: '',
        password: password,
        email: userCredential.user!.email!,
      );

      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set(userModel.toMap());

      Navigator.pop(context);

      wrongPassEmail('Signed Up Successfully');
    } on FirebaseAuthException catch (e) {
      Navigator.pop(context);

      log(e.code);
      if (e.code == 'invalid-credential') {
        wrongPassEmail('Incorrect Email & Password');
      } else {
        wrongPassEmail(e.code.replaceAllMapped('-', (match) => ' '));
      }
    }
  }

  Future<void> signUpWithPhone(String phonenumber, String phonecode) async {
    log('Attempting to verify phone number: $phonenumber and code: $phonecode');
    try {
      log('verifying...');
      await _auth.verifyPhoneNumber(
        phoneNumber: phonecode + phonenumber,
        timeout: const Duration(seconds: 10),
        verificationCompleted: (PhoneAuthCredential credential) async {
          log('Verification completed with credential: $credential');
          try {
            await _auth.signInWithCredential(credential);
            log('User signed in automatically.');
            Get.snackbar('Success', 'Logged in automatically');
            Get.offAll(const CustomNavBar());
          } catch (e) {
            log('Automatic sign-in failed: $e');
            Get.snackbar('Error', 'Automatic sign-in failed: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          log('Verification Failed: ${e.code} - ${e.message}');
          Get.snackbar('Error', e.message ?? 'Phone verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          log('Code sent. Verification ID: $verificationId');
          this.verificationId.value = verificationId;
          Get.snackbar('OTP Sent', 'Please check your phone for the OTP');
          phoneCode.value = phonecode;
          phoneNumber.value = phonenumber;
          Get.to(const OtpScreen(login: false));
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          log('Code auto-retrieval timeout. Verification ID: $verificationId');
          this.verificationId.value = verificationId;
          log('OTP auto-retrieval timed out');
        },
      );
    } catch (e) {
      log('Error during phone sign-up: $e');
      Get.snackbar('Error', 'Failed to sign up with phone: $e');
    }
  }

  // Function to verify the OTP
  Future<void> verifyOTP(String otpCode, bool login) async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId.value,
        smsCode: otpCode,
      );
      await _auth.signInWithCredential(credential);
      Get.snackbar('Success', 'Phone number verified successfully');
      if (login) {
        Get.offAll(const CustomNavBar());
      } else {
        Get.to(const CreateAccount());
      }
    } catch (e) {
      Get.snackbar('Error', 'Invalid OTP or Verification Failed');
    }
  }

  Future<void> loginSignUpWithPhone(
      String phoneCode, String phoneNumber) async {
    log(phoneNumber);
    try {
      // Check if the user exists in Firestore (you need to set this up for your app)
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .where('phoneNumber', isEqualTo: phoneNumber)
          .get();
      // If user does not exist, show an error message and return
      if (userDoc.docs.isEmpty) {
        Get.snackbar('Error', 'User does not exist. Please sign up first.');
        return;
      }
      final fullPhoneNumber = phoneCode + phoneNumber;
      // Proceed with the phone authentication flow
      await _auth.verifyPhoneNumber(
        phoneNumber: fullPhoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
          Get.snackbar('Success', 'Logged in automatically');
        },
        verificationFailed: (FirebaseAuthException e) {
          Get.snackbar('Error', e.message!);
        },
        codeSent: (String verificationId, int? resendToken) {
          this.verificationId.value = verificationId;
          Get.snackbar('OTP Sent', 'Please check your phone for the OTP');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          this.verificationId.value = verificationId;
        },
      );

      Get.to(const OtpScreen(
        login: true,
      ));
    } catch (e) {
      Get.snackbar('Error', 'Failed to sign in: $e');
    }
  }

  // Future<void> loginVerifyOTP(String otpCode, bool login) async {
  //   try {
  //     PhoneAuthCredential credential = PhoneAuthProvider.credential(
  //       verificationId: verificationId.value,
  //       smsCode: otpCode,
  //     );
  //     await _auth.signInWithCredential(credential);
  //     Get.snackbar('Success', 'Phone number verified successfully');
  //     Get.offAll(CustomNavBar());
  //   } catch (e) {
  //     Get.snackbar('Error', 'Invalid OTP or Verification Failed');
  //   }
  // }

  Future<void> resetPassword(
      String email, String newPassword, String resetCode) async {
    try {
      await FirebaseAuth.instance
          .confirmPasswordReset(code: resetCode, newPassword: newPassword);
    } catch (e) {
      print('Error resetting password: $e');
    }
  }

  void linkEmailAndPassword(
      String email, String password, String name, BuildContext context) async {
    if (email.isEmpty || password.isEmpty || name.isEmpty) {
      Get.snackbar('Error', 'Please fill in all the fields');

      return;
    }

    bool isEmailValid =
        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
    if (!isEmailValid) {
      Get.snackbar('Error', 'Invalid email format');
      return;
    }

    if (password.length < 6) {
      Get.snackbar('Error', 'Password must be at least 6 characters long');
      return;
    }

    showDialog(
        context: context,
        builder: (context) {
          return const Center(
              child: CustomLoadingIndicator(
            size: 40,
          ));
        });

    try {
      User? currentUser = _auth.currentUser;

      // Link email & password credentials to the phone-authenticated user
      final AuthCredential credential =
          EmailAuthProvider.credential(email: email, password: password);
      await currentUser!.linkWithCredential(credential);

      // Create a user model
      UserModel userModel = UserModel(
        id: currentUser.uid,
        name: name,
        email: email,
        password: password,
        phoneNumber: phoneNumber.value,
        phoneCode: phoneCode.value,
      );

      // Store user details in Firestore
      await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .set(userModel.toMap());

      (context, 'Account created and linked successfully!');
      Get.offAll(const CustomNavBar());
    } on FirebaseAuthException catch (e) {
      Navigator.pop(context);
      Get.snackbar('Error', e.message ?? 'An error occurred during linking');
    }
  }

  Future<void> loginWithEmailAndPassword(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Email and password cannot be empty.");
      return;
    }

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      if (userCredential.user != null &&
          userCredential.user!.email == 'admin@admin.com') {
        Get.offAll(() => const AdminNavBar());
      } else {
        Get.offAll(() => const CustomNavBar());
      }

      Get.snackbar("Success", "Logged in successfully.");
    } catch (e) {
      Get.snackbar("Error", "Failed to log in: $e");
    }
  }

  void logOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      Get.snackbar('Logged Out', 'You have successfully logged out.');

      Get.offAll(() => const OnBoardingScreens());
    } catch (e) {
      Get.snackbar('Error', 'Failed to log out: $e');
    }
  }
}
