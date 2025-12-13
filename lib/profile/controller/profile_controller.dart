// lib/profile/controller/profile_controller.dart

import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
// import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:http/http.dart' as http;
import 'package:swappin_numbers/constants/environment.dart';

import '../../auth/model/User_model.dart';

class ProfileController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Observable user model
  var userModel = Rxn<UserModel>();

  // To indicate loading state
  var isLoading = false.obs;
  var otpVerified = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUser();
  }

  /// Fetch current user data from Firestore and set isEmailVerified
  Future<void> fetchUser() async {
    try {
      isLoading.value = true;

      // Get the current Firebase Auth user - force reload first
      if (_auth.currentUser != null) {
        await _auth.currentUser!.reload();
      }

      User? currentUser = _auth.currentUser;
      if (currentUser == null) {
        log('No authenticated user found');
        return;
      }

      String uid = currentUser.uid;
      log('Fetching user data for UID: $uid, Email: ${currentUser.email}');

      // Get user document from Firestore
      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();

      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        log('User data found: ${data['email']}');

        // Create new UserModel with fresh data
        userModel.value = UserModel.fromMap(data);

        // Force update observers
        userModel.refresh();

        log('User profile loaded successfully: ${userModel.value?.email}');
      } else {
        log('User document does not exist in Firestore for UID: $uid');
        userModel.value = null;
      }
    } catch (e) {
      log('Error fetching user data: $e');
      userModel.value = null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Update content filter level preference
  Future<void> updateContentFilterLevel(String level) async {
    try {
      isLoading.value = true;
      String uid = _auth.currentUser!.uid;

      // Update in Firestore
      await _firestore.collection('users').doc(uid).update({
        'contentFilterLevel': level,
      });

      // Update local model
      userModel.update((user) {
        if (user != null) {
          user.contentFilterLevel = level;
        }
      });

      Get.snackbar('Success', 'Content filter settings updated.');
    } catch (e) {
      Get.snackbar(
          'Error', 'Failed to update content filter settings: ${e.toString()}');
      log('Error updating content filter: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Get blocked users
  Future<List<String>> getBlockedUsers() async {
    try {
      isLoading.value = true;
      String uid = _auth.currentUser!.uid;

      DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        Map<String, dynamic> data = userDoc.data() as Map<String, dynamic>;
        return List<String>.from(data['blockedUsers'] ?? []);
      }
      return [];
    } catch (e) {
      log('Error fetching blocked users: $e');
      return [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Re-authenticate the user
  Future<bool> reAuthenticate(String currentPassword) async {
    try {
      isLoading.value = true;
      User? user = _auth.currentUser;
      if (user == null) return false;

      AuthCredential credential = EmailAuthProvider.credential(
          email: user.email!, password: currentPassword);
      user.reload();

      await user.reauthenticateWithCredential(credential);
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Re-authentication failed. $e.',
      );
      log(e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Upload image to Firebase Storage and update userAvatar in Firestore
  Future<String?> uploadImage(File file) async {
    try {
      isLoading.value = true;
      String uid = _auth.currentUser!.uid;
      String fileName = path.basename(file.path);
      Reference storageRef =
          _storage.ref().child('user_avatars').child(uid).child(fileName);

      UploadTask uploadTask = storageRef.putFile(file);
      TaskSnapshot snapshot = await uploadTask;

      String downloadURL = await snapshot.ref.getDownloadURL();

      // Update user document with new avatar URL
      await _firestore.collection('users').doc(uid).update({
        'userAvatar': downloadURL,
      });

      // Update local user model
      userModel.update((user) {
        user?.userAvatar = downloadURL;
      });

      // **Update all posts where userId matches the current user's ID**
      QuerySnapshot postsSnapshot = await _firestore
          .collection('posts')
          .where('userId', isEqualTo: uid)
          .get();

      for (QueryDocumentSnapshot postDoc in postsSnapshot.docs) {
        await postDoc.reference.update({
          'userAvatar': downloadURL,
        });
      }

      // Optionally, notify the UI about the successful upload
      return downloadURL;
    } catch (e) {
      Get.snackbar('Error', 'Failed to upload image.',
          snackPosition: SnackPosition.TOP);
      log(e.toString());
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Send password reset email to the user
  Future<void> sendPasswordResetEmail() async {
    try {
      isLoading.value = true;
      String email = _auth.currentUser!.email!;
      await _auth.sendPasswordResetEmail(email: email);
      // Consider handling success in the UI layer
    } catch (e) {
      Get.snackbar('Error', 'Failed to send password reset email.',
          snackPosition: SnackPosition.TOP);
      log(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> sendVerificationAndMonitor(String email) async {
    try {
      // Check if the email is being changed
      bool isEmailChanged = email != _auth.currentUser!.email;

      if (isEmailChanged) {
        // Send the email verification link
        await _auth.currentUser!.verifyBeforeUpdateEmail(email);

        Get.snackbar(
          'Email Verification',
          'A verification link has been sent to your new email address. Please verify it.',
        );

        // Wait for email verification
        bool isEmailVerified = false;

        while (!isEmailVerified) {
          await Future.delayed(
              const Duration(seconds: 5)); // Poll every 5 seconds
          await _auth.currentUser!
              .reload(); // Reload the user to get updated info

          _auth.currentUser!.reload();
          isEmailVerified = _auth.currentUser!.emailVerified;

          log(_auth.currentUser!.emailVerified.toString());
          log(_auth.currentUser!.email.toString());
        }

        if (isEmailVerified) {
          // Get.snackbar('Success', 'Email has been successfully verified.');
          return true;
        } else {
          Get.snackbar('Error', 'Email verification failed. Please try again.');
          _auth.currentUser!.reload();
          return false;
        }
      } else {
        // If the email is not changed, no need to verify
        return true;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to send verification. Please try again.');
      log(e.toString());
      return false;
    }
  }

  Future<void> updateProfileAfterVerification({
    required String fullName,
    String? password,
    required String SSN,
    required String address,
    required String dateOfBirth,
    required String gender,
    File? profileImage,
  }) async {
    _auth.currentUser!.reload();

    try {
      isLoading.value = true;
      String uid = _auth.currentUser!.uid;

      if (profileImage != null) {
        await uploadImage(profileImage);
      }

      Map<String, dynamic> updateData = {
        'name': fullName,
        'SSN': SSN,
        'address': address,
        'dateOfBirth': dateOfBirth,
        'gender': gender,
      };

      if (password != null && password.isNotEmpty) {
        await _auth.currentUser!.updatePassword(password);
        updateData['password'] = password;
      }

      await _firestore.collection('users').doc(uid).update(updateData);

      await fetchUser();
      Get.snackbar('Success', 'Profile updated successfully.');
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile. Please try again.');
      log(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Function to verify the phone number
  Future<void> verifyPhoneNumber(
      String phoneNumber,
      Function(String) verificationCompleted,
      Function(String) verificationFailed,
      Function(String) codeSent,
      Function(String) codeAutoRetrievalTimeout) async {
    try {
      isLoading.value = true;
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(minutes: 1),
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await _auth.currentUser!.updatePhoneNumber(credential);
            verificationCompleted("Phone number updated successfully");
          } catch (e) {
            verificationFailed(
                "Failed to update phone number: ${e.toString()}");
          } finally {
            isLoading.value = false;
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          isLoading.value = false;
          verificationFailed("Failed to verify phone number: ${e.message}");
        },
        codeSent: (String verificationId, int? resendToken) {
          isLoading.value = false;
          codeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          isLoading.value = false;
          codeAutoRetrievalTimeout(verificationId);
        },
      );
    } catch (e) {
      isLoading.value = false;
      verificationFailed("Failed to verify phone number: ${e.toString()}");
    }
  }

  /// Update phone number with verification code
  Future<Map<String, dynamic>> updatePhoneNumber(
      String verificationId, String smsCode) async {
    try {
      isLoading.value = true;
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updatePhoneNumber(credential);
        // Optionally, you might want to update the phone number in your database as well
        return {
          'success': true,
          'message': 'Phone number verified successfully!'
        };
      }
      return {'success': false, 'message': 'User not found. Please try again.'};
    } catch (e) {
      log('Error updating phone number: $e');
      String errorMessage = 'Failed to verify OTP. Please try again.';

      if (e.toString().contains('session-expired') ||
          e.toString().contains('expired')) {
        errorMessage = 'The SMS code has expired. Please request a new code.';
      } else if (e.toString().contains('invalid-verification-code')) {
        errorMessage = 'Invalid OTP code. Please check and try again.';
      } else if (e.toString().contains('too-many-requests')) {
        errorMessage = 'Too many attempts. Please wait before trying again.';
      }

      return {'success': false, 'message': errorMessage};
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateSubscriptionStatusInFirestore(String userId) async {
    try {
      // Reference to the user's document in Firestore
      final userDoc =
          FirebaseFirestore.instance.collection('users').doc(userId);

      // Update the required fields
      await userDoc.update({
        'isSubscribed': false,
        'isSubscribedWithCourses': false,
        'subscriptionStatus': 'Inactive',
      });

      log("Subscription status updated successfully for user: $userId");
      // Get.snackbar("Oops",
      //     "Your Subscription has ended, Your Session has expired you need to login again!");
      // _auth.signOut();
    } catch (error) {
      log("Failed to update subscription status in Firestore: $error");
    }
  }

  Future<String> getSubscriptionStatus() async {
    if (FirebaseAuth.instance.currentUser?.email == "aneeqa178@gmail.com") {
      log("Admin is logged in, skipping subscription status check");
      return "Active";
    }
    // Check if subscriptionId is empty or null
    if (userModel.value == null || userModel.value!.subscriptionId.isEmpty) {
      log('Subscription ID is empty or null, skipping API call');
      return "NoSubscription";
    }

    // Use Firebase functions to check subscription status (secure approach)
    // This follows the same pattern as the web application
    try {
      String? authToken = await _auth.currentUser?.getIdToken();
      if (authToken == null) {
        return "Error";
      }

      final url = Uri.parse('https://api-xmoaqn3sna-uc.a.run.app/check');
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      };
      final body = jsonEncode({
        "subscriptionId": userModel.value!.subscriptionId,
      });

      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final status = responseData['status'] ?? 'unknown';
        log("Subscription Status from Firebase: $status");
        return status;
      } else {
        log("Error fetching subscription status: ${response.body}");
        return "Error";
      }
    } catch (error) {
      log("Error in getSubscriptionStatus: $error");
      return "Error";
    }
  }

  /// Delete the user's account and related data
  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      final User? user = _auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final String uid = user.uid;

      // 1. Delete user posts
      QuerySnapshot postsSnapshot = await _firestore
          .collection('posts')
          .where('userId', isEqualTo: uid)
          .get();

      for (QueryDocumentSnapshot postDoc in postsSnapshot.docs) {
        await postDoc.reference.delete();
      }

      // 2. Delete user comments
      QuerySnapshot commentsSnapshot = await _firestore
          .collection('comments')
          .where('userId', isEqualTo: uid)
          .get();

      for (QueryDocumentSnapshot commentDoc in commentsSnapshot.docs) {
        await commentDoc.reference.delete();
      }

      // 3. Delete user profile data from Firestore
      await _firestore.collection('users').doc(uid).delete();

      // 4. Delete user avatar from Storage if it exists
      if (userModel.value?.userAvatar != null &&
          userModel.value!.userAvatar.isNotEmpty) {
        try {
          // Extract the file path from the URL
          String filePath =
              userModel.value!.userAvatar.split('user_avatars/')[1];
          await _storage.ref().child('user_avatars').child(filePath).delete();
        } catch (storageError) {
          // Continue with account deletion even if avatar deletion fails
          log('Error deleting avatar: $storageError');
        }
      }

      // 5. Delete the Firebase Auth user account
      await user.delete();

      log('Account successfully deleted');
    } catch (e) {
      log('Error deleting account: $e');
      throw Exception('Failed to delete account: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadUserProfile() async {
    try {
      isLoading.value = true;

      // Force reload the current user to ensure we have the latest data
      try {
        final currentUser = _auth.currentUser;
        if (currentUser != null) {
          await currentUser.reload();
        }
      } catch (e) {
        log('Error reloading user: $e');
      }

      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc =
            await _firestore.collection('users').doc(user.uid).get();
        // Rest of the method...
      }
    } catch (e) {
      // Error handling...
    } finally {
      isLoading.value = false;
    }
  }

  /// Cancel user subscription
  ///
  /// Calls Firebase Functions to handle cancellation.
  /// The Firebase function will:
  /// - Cancel the subscription with Authorize.Net
  /// - Update the user's Firestore document
  /// No manual Firestore updates needed here.
  Future<Map<String, dynamic>> cancelSubscription() async {
    try {
      isLoading.value = true;

      String? userId = _auth.currentUser?.uid;
      if (userId == null) {
        return {'success': false, 'message': 'User not authenticated'};
      }

      // Get the auth token
      String? authToken = await _auth.currentUser?.getIdToken();
      if (authToken == null) {
        return {
          'success': false,
          'message': 'Failed to get authentication token'
        };
      }

      final url = Uri.parse(Environment.cancelSubscriptionApiUrl);
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
        'x-test-key': '5E7EA43FB89465BD58ED32284E2A6'
      };
      final body = jsonEncode({
        "userId": userId,
      });

      final response = await http.post(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        // Firebase function handles all Firestore updates
        // Just refresh local user data to reflect the changes
        await fetchUser();

        final responseData = jsonDecode(response.body);
        Get.snackbar('Success', 'Subscription cancelled successfully');
        return {
          'success': true,
          'message': 'Subscription cancelled successfully',
          'currentPeriodEnd': responseData['currentPeriodEnd'],
          'remainingDays': responseData['remainingDays'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        String errorMessage =
            errorData['error'] ?? 'Failed to cancel subscription';

        // Handle specific error messages
        if (errorMessage.contains('Apple Pay')) {
          errorMessage =
              'Apple Pay subscriptions cannot be cancelled from the app.';
        } else if (errorMessage.contains('already cancelled')) {
          errorMessage = 'Your subscription is already cancelled.';
        }

        Get.snackbar('Error', errorMessage);
        return {'success': false, 'message': errorMessage};
      }
    } catch (e) {
      log('Error cancelling subscription: $e');
      Get.snackbar('Error', 'Failed to cancel subscription. Please try again.');
      return {'success': false, 'message': 'Failed to cancel subscription'};
    } finally {
      isLoading.value = false;
    }
  }
}
