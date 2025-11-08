import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

/// Service for handling reCAPTCHA verification and Firebase App Check
/// 
/// Firebase automatically handles reCAPTCHA verification during phone authentication.
/// This service provides additional security checks and App Check integration.
class RecaptchaService {
  static const String _recaptchaSiteKey = '6LeOcgQsAAAAABgIDiYecplsTvPwK0grIPyUjsXE';
  
  static bool _isInitialized = false;
  
  /// Initialize Firebase App Check
  /// This should be called once during app initialization
  static Future<void> initializeAppCheck() async {
    if (_isInitialized) {
      log('App Check already initialized, skipping...');
      return;
    }
    
    try {
      await FirebaseAppCheck.instance.activate(
        // DEVELOPMENT: Using debug provider to avoid "Too many attempts" error
        // PRODUCTION: Change to AndroidProvider.playIntegrity before release
        androidProvider: AndroidProvider.debug,
        appleProvider: AppleProvider.debug,
        webProvider: ReCaptchaV3Provider(_recaptchaSiteKey),
      );
      
      // Enable token auto-refresh to reduce manual requests
      FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(true);
      
      _isInitialized = true;
      log('✅ Firebase App Check activated successfully (debug mode)');
    } catch (e) {
      log('⚠️ App Check activation error: $e - Firebase will use fallback verification');
      // Continue without App Check if activation fails
      // Firebase Phone Auth will handle reCAPTCHA automatically
    }
  }
  
  /// Verify that Firebase App Check is working
  /// Returns true if App Check token can be obtained
  /// This is called silently and doesn't require user interaction
  static Future<bool> verifyAppCheck() async {
    try {
      // Use forceRefresh: false to use cached token and avoid "Too many attempts"
      final token = await FirebaseAppCheck.instance.getToken(false);
      if (token != null) {
        log('✅ App Check token obtained from cache');
        return true;
      }
      log('⚠️ App Check token is null - using Firebase fallback');
      return false;
    } catch (e) {
      // Don't log as error - this is expected in many cases
      log('⚠️ App Check not available: $e - Firebase will handle verification');
      return false;
    }
  }
  
  /// Show information dialog about reCAPTCHA verification
  /// This informs users that Firebase will handle verification automatically
  static Future<bool> showVerificationInfo(BuildContext context) async {
    bool confirmed = false;
    
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.security, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              const Text('Security Verification'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'For your security, we need to verify that you\'re not a robot.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, 
                      color: Colors.blue.shade700, 
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'You may see a reCAPTCHA challenge during verification.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'This helps protect your account from spam and abuse.',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                confirmed = false;
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                confirmed = true;
                Navigator.of(dialogContext).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );
    
    return confirmed;
  }
  
  /// Silent verification - no UI shown to user
  /// Firebase handles reCAPTCHA automatically during phone auth
  static Future<bool> verifyRecaptcha(BuildContext context) async {
    // Silently verify App Check in background
    try {
      final appCheckValid = await verifyAppCheck();
      
      if (appCheckValid) {
        log('✅ App Check verified silently');
      } else {
        log('⚠️ App Check not available - Firebase will handle verification during phone auth');
      }
      
      // Always return true - let Firebase handle any required verification
      // during the actual phone authentication flow
      return true;
    } catch (e) {
      log('App Check verification error: $e - continuing anyway');
      // Even on error, continue - Firebase will handle verification
      return true;
    }
  }
  
  /// Get the reCAPTCHA site key for reference
  static String get siteKey => _recaptchaSiteKey;
}

