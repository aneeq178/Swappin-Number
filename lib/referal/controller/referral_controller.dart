import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../model/referral_models.dart';

class ReferralController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var isLoading = false.obs;
  var referralUsers = <ReferralUser>[].obs;
  var currentUserReferrals = <String>[].obs;
  var eligibilityStatus = EligibilityStatus().obs;
  var existingPayout = Rxn<Payout>();
  var isPayoutPending = false.obs;
  var userPayouts = <Map<String, dynamic>>[].obs;

  // Constants
  static const double payoutAmount = 20.0;

  @override
  void onInit() {
    super.onInit();
    // Listen to authentication state changes
    _auth.authStateChanges().listen((User? user) {
      if (user != null) {
        clearAllData();
        // User logged in, fetch their data
        log('User logged in: ${user.uid}, fetching referral data');
        fetchCurrentUserReferrals();
        fetchUserPayouts();
      } else {
        // User logged out, clear all data
        log('User logged out, clearing referral data');
        clearAllData();
      }
    });
  }

  /// Clear all data when user logs out
  void clearAllData() {
    log('Clearing all referral data - user logged out or data invalid');
    referralUsers.clear();
    currentUserReferrals.clear();
    userPayouts.clear();
    eligibilityStatus.value = EligibilityStatus();
    existingPayout.value = null;
    isLoading.value = false;
  }

  /// Manually refresh all data for the current user
  Future<void> refreshData() async {
    await fetchCurrentUserReferrals();
    await fetchUserPayouts();
  }

  /// Fetch current user's referral list
  Future<void> fetchCurrentUserReferrals() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        clearAllData();
        return;
      }

      final userDoc =
          await _firestore.collection('users').doc(currentUser.uid).get();
      if (userDoc.exists) {
        final userData = userDoc.data();
        final referrals = List<String>.from(userData?['referrals'] ?? []);
        currentUserReferrals.value = referrals;
        log('Found ${referrals.length} referrals for user: ${currentUser.uid}');

        // Fetch detailed user information for each referral
        await fetchReferralUsersDetails();
      } else {
        // User document doesn't exist, clear data
        log('User document not found in Firestore, clearing data');
        clearAllData();
      }
    } catch (e) {
      log('Error fetching user referrals: $e');
      clearAllData();
      Get.snackbar('Error', 'Failed to fetch referrals');
    }
  }

  /// Fetch detailed information for all referred users
  Future<void> fetchReferralUsersDetails() async {
    try {
      isLoading.value = true;
      final List<ReferralUser> users = [];

      for (String userId in currentUserReferrals) {
        final userDoc = await _firestore.collection('users').doc(userId).get();
        if (userDoc.exists) {
          final user = ReferralUser.fromMap(userDoc.data()!, userId);
          users.add(user);
        }
      }

      referralUsers.value = users;
      log('Fetched ${users.length} referral user details');
    } catch (e) {
      log('Error fetching referral users details: $e');
      Get.snackbar('Error', 'Failed to fetch user details');
    } finally {
      isLoading.value = false;
    }
  }

  /// Check eligibility status for a specific user
  Future<EligibilityStatus> checkEligibility(ReferralUser user) async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return EligibilityStatus();

      bool isPayoutEligible = false;
      bool isCurrentMonthPaid = false;
      bool canGetCashPayouts = currentUserReferrals.length >= 1;

      // Check payout eligibility based on subscription type
      if (user.subscriptionType?.toLowerCase() == "months") {
        if (user.activeDays >= 90 && user.onTimePayments >= 3) {
          isPayoutEligible = true;
        }
      } else if (user.subscriptionType?.toLowerCase() == "annual") {
        if (user.activeDays >= 90) {
          isPayoutEligible = true;
        }
      }

      // Check if payout already exists for current month
      final now = DateTime.now();
      final payoutQuery = await _firestore
          .collection('payouts')
          .where('referrer', isEqualTo: currentUser.uid)
          .where('referee', isEqualTo: user.id)
          .where('month', isEqualTo: now.month)
          .where('year', isEqualTo: now.year)
          .get();

      if (payoutQuery.docs.isNotEmpty) {
        isCurrentMonthPaid = true;
        final payoutData = payoutQuery.docs.first.data();
        existingPayout.value =
            Payout.fromMap(payoutData, payoutQuery.docs.first.id);
      }

      return EligibilityStatus(
        isPayoutEligible: isPayoutEligible,
        isCurrentMonthPaid: isCurrentMonthPaid,
        canGetCashPayouts: canGetCashPayouts,
      );
    } catch (e) {
      log('Error checking eligibility: $e');
      return EligibilityStatus();
    }
  }

  /// Apply for payout
  Future<bool> applyForPayout(ReferralUser user, PayoutType payoutType) async {
    try {
      isPayoutPending.value = true;
      final currentUser = _auth.currentUser;
      if (currentUser == null) return false;

      // Get current user data
      final currentUserDoc =
          await _firestore.collection('users').doc(currentUser.uid).get();
      if (!currentUserDoc.exists) return false;

      final currentUserData = currentUserDoc.data()!;
      final eligibility = await checkEligibility(user);

      if (!eligibility.isPayoutEligible) {
        Get.snackbar('Error', 'Payout not eligible');
        return false;
      }

      if (eligibility.isCurrentMonthPaid) {
        Get.snackbar('Error', 'Payout already applied for current month');
        return false;
      }

      if (payoutType == PayoutType.cashPayout &&
          !eligibility.canGetCashPayouts) {
        Get.snackbar('Error', 'You do not qualify for cash payouts');
        return false;
      }

      final now = DateTime.now();
      final payoutData = Payout(
        referrer: currentUser.uid,
        referee: user.id,
        referrerName: currentUserData['name'] ?? '',
        refereeName: user.name,
        RefereeEmail: user.email,
        month: now.month,
        year: now.year,
        amount: payoutAmount,
        type: payoutType,
        status: PayoutStatus.pending,
        createdAt: now,
      );

      await _firestore.collection('payouts').add(payoutData.toMap());

      Get.snackbar('Success', 'Payout applied successfully');

      // Refresh eligibility status
      eligibilityStatus.value = await checkEligibility(user);

      return true;
    } catch (e) {
      log('Error applying for payout: $e');
      Get.snackbar('Error', 'Failed to apply for payout');
      return false;
    } finally {
      isPayoutPending.value = false;
    }
  }

  /// Fetch payouts for current user
  Future<void> fetchUserPayouts() async {
    try {
      isLoading.value = true;
      final currentUser = _auth.currentUser;
      if (currentUser == null) {
        userPayouts.clear();
        return;
      }

      // Get payouts where current user is the referrer
      final payoutsSnapshot = await _firestore
          .collection('payouts')
          .where('referrer', isEqualTo: currentUser.uid)
          .get();

      final payouts = await Future.wait(payoutsSnapshot.docs.map((doc) async {
        final data = doc.data();
        // Get referee user data to get their name and email
        final refereeDoc =
            await _firestore.collection('users').doc(data['referee']).get();
        final refereeData = refereeDoc.data() ?? {};

        // Standardize status value to match dropdown options
        String status = (data['status'] ?? 'PENDING').toString().toUpperCase();
        if (!['PENDING', 'PAID', 'REJECTED'].contains(status)) {
          status = 'PENDING';
        }

        return {
          'id': doc.id,
          'name': refereeData['name'] ?? 'Unknown',
          'email': refereeData['email'] ?? 'No email',
          'amount': data['amount'] ?? 0.0,
          'status': status,
          'selected': false,
        };
      }));

      userPayouts.value = payouts;
      log('Fetched ${payouts.length} payouts for user');
    } catch (e) {
      log('Error fetching user payouts: $e');
      userPayouts.clear();
      Get.snackbar('Error', 'Failed to fetch payout data');
    } finally {
      isLoading.value = false;
    }
  }

  /// Update payout status
  Future<void> updatePayoutStatus(String payoutId, String newStatus) async {
    try {
      // Ensure status is uppercase for consistency
      final status = newStatus.toUpperCase();
      await _firestore.collection('payouts').doc(payoutId).update({
        'status': status,
      });

      // Refresh payouts after update
      await fetchUserPayouts();

      Get.snackbar('Success', 'Payout status updated');
    } catch (e) {
      log('Error updating payout status: $e');
      Get.snackbar('Error', 'Failed to update payout status');
    }
  }

  /// Toggle payout selection
  void togglePayoutSelection(int index) {
    if (index >= 0 && index < userPayouts.length) {
      final payout = Map<String, dynamic>.from(userPayouts[index]);
      payout['selected'] = !payout['selected'];
      userPayouts[index] = payout;
      userPayouts.refresh();
    }
  }

  /// Get formatted date string for payout
  String getPayoutDateString(int month, int year) {
    final date = DateTime(year, month);
    final monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return '${monthNames[month - 1]}, $year';
  }

  /// Get progress percentage for payments
  double getPaymentProgress(int onTimePayments) {
    return (onTimePayments / 3.0).clamp(0.0, 1.0);
  }

  /// Get progress percentage for active days
  double getActiveDaysProgress(int activeDays) {
    return (activeDays / 90.0).clamp(0.0, 1.0);
  }

  /// Check if step is completed for payment progress
  bool isPaymentStepCompleted(int step, int onTimePayments) {
    return onTimePayments >= step;
  }

  /// Check if step is completed for active days progress
  bool isActiveDaysStepCompleted(int targetDays, int activeDays) {
    return activeDays >= targetDays;
  }
}
