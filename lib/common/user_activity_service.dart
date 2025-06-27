import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UserActivityService extends GetxController with WidgetsBindingObserver {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  static UserActivityService get instance => Get.find<UserActivityService>();
  
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _setUserActive(); // Set user as active when service initializes
  }
  
  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _setUserInactive(); // Set user as inactive when service closes
    super.onClose();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    switch (state) {
      case AppLifecycleState.resumed:
        log('App resumed - setting user as active');
        _setUserActive();
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        log('App paused/inactive/detached/hidden - setting user as inactive');
        _setUserInactive();
        break;
    }
  }
  
  /// Set user as active and update lastActiveAt timestamp
  Future<void> _setUserActive() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      await _firestore.collection('users').doc(user.uid).update({
        'isActive': true,
        'lastActiveAt': DateTime.now().toIso8601String(),
      });
      
      log('User ${user.uid} set as active');
    } catch (e) {
      log('Error setting user as active: $e');
    }
  }
  
  /// Set user as inactive
  Future<void> _setUserInactive() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      await _firestore.collection('users').doc(user.uid).update({
        'isActive': false,
        'lastActiveAt': DateTime.now().toIso8601String(),
      });
      
      log('User ${user.uid} set as inactive');
    } catch (e) {
      log('Error setting user as inactive: $e');
    }
  }
  
  /// Manually set user as active (call this when user navigates to home screen)
  Future<void> setUserActive() async {
    await _setUserActive();
  }
  
  /// Get active users count for admin dashboard
  static Future<int> getActiveUsersCount() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('isActive', isEqualTo: true)
          .get();
      
      return snapshot.docs.length;
    } catch (e) {
      log('Error getting active users count: $e');
      return 0;
    }
  }
  
  /// Get active users for a specific time range
  static Future<Map<String, int>> getActiveUsersForTimeRange(int days) async {
    try {
      final now = DateTime.now();
      final startDate = now.subtract(Duration(days: days));
      
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('lastActiveAt', isGreaterThan: startDate.toIso8601String())
          .get();
      
      // Group users by date
      Map<String, int> dailyActiveUsers = {};
      
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final lastActiveAtStr = data['lastActiveAt'] as String?;
        
        if (lastActiveAtStr != null) {
          final lastActiveAt = DateTime.parse(lastActiveAtStr);
          final dateKey = '${lastActiveAt.month.toString().padLeft(2, '0')}/${lastActiveAt.day.toString().padLeft(2, '0')}';
          
          dailyActiveUsers[dateKey] = (dailyActiveUsers[dateKey] ?? 0) + 1;
        }
      }
      
      // Fill missing dates with 0
      for (int i = 0; i < days; i++) {
        final date = now.subtract(Duration(days: i));
        final dateKey = '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
        dailyActiveUsers[dateKey] = dailyActiveUsers[dateKey] ?? 0;
      }
      
      return dailyActiveUsers;
    } catch (e) {
      log('Error getting active users for time range: $e');
      return {};
    }
  }
  
  /// Clean up inactive users periodically (users inactive for more than 30 minutes)
  static Future<void> cleanupInactiveUsers() async {
    try {
      final thirtyMinutesAgo = DateTime.now().subtract(const Duration(minutes: 30));
      
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('isActive', isEqualTo: true)
          .where('lastActiveAt', isLessThan: thirtyMinutesAgo.toIso8601String())
          .get();
      
      final batch = FirebaseFirestore.instance.batch();
      
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'isActive': false});
      }
      
      await batch.commit();
      log('Cleaned up ${snapshot.docs.length} inactive users');
    } catch (e) {
      log('Error cleaning up inactive users: $e');
    }
  }
} 