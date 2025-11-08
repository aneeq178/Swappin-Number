# reCAPTCHA Integration Guide for Flutter App

## Overview

This guide explains how reCAPTCHA has been integrated into your Flutter app for Firebase Phone Authentication. The integration uses **Firebase App Check** which provides automated security verification including reCAPTCHA.

## Your reCAPTCHA Key

**Site Key:** `6LeOcgQsAAAAABgIDiYecplsTvPwK0grIPyUjsXE`

This key is configured in:
- `lib/auth/services/recaptcha_service.dart`

## How It Works

### 1. **Firebase App Check Integration**

Firebase App Check automatically handles reCAPTCHA verification across different platforms:

- **Android**: Uses Play Integrity API (formerly SafetyNet)
- **iOS**: Uses App Attest API  
- **Web**: Uses reCAPTCHA v3 automatically

When users attempt phone authentication, Firebase will:
1. First try platform-specific verification (Play Integrity on Android, App Attest on iOS)
2. If that's unavailable, automatically fall back to reCAPTCHA challenge
3. Handle the entire verification flow transparently

### 2. **Signup Flow Integration**

The signup flow now includes security verification:

```
User fills form → Security Verification → Phone OTP → Agreement → Complete Signup
```

**Files Modified:**
- `lib/auth/view/combined_signup.dart` - Added reCAPTCHA verification step
- `lib/auth/services/recaptcha_service.dart` - Created service for verification
- `lib/main.dart` - Initialize Firebase App Check at startup
- `pubspec.yaml` - Added `firebase_app_check` dependency

## Setup Instructions

### Step 1: Install Dependencies

Run this command in your project directory:

```bash
flutter pub get
```

This will install the `firebase_app_check: ^0.3.1+3` package.

### Step 2: Android Configuration

#### A. Add SHA-256 Fingerprint to Firebase

1. Open PowerShell and run:
```powershell
keytool -list -v -alias androiddebugkey -keystore %USERPROFILE%\.android\debug.keystore
```
Password: `android` (default)

2. Copy the **SHA-256** fingerprint from the output
3. Go to [Firebase Console](https://console.firebase.google.com)
4. Select your project → Project Settings
5. Under "Your apps" → Android app → Add the SHA-256 fingerprint

For **release builds**, also add your release keystore SHA-256:
```powershell
keytool -list -v -alias your-alias -keystore path\to\your\release.keystore
```

#### B. Enable Android Device Verification API

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Select your Firebase project
3. Navigate to **APIs & Services** → **Library**
4. Search for "Android Device Verification API"
5. Click **Enable**

#### C. Update `android/app/build.gradle` (if needed)

Ensure you have the latest Google Services plugin:

```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.4.0'
}
```

### Step 3: iOS Configuration (Optional - for future iOS builds)

1. Enable App Attest in your Apple Developer account
2. Add the App Attest capability to your iOS app
3. Update `ios/Runner/Info.plist` if needed

### Step 4: Web Configuration

The web platform uses reCAPTCHA v3 automatically. No additional configuration needed since the site key is already configured in the code.

### Step 5: Firebase Console Configuration

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Navigate to **Build** → **App Check**
3. Register your app for App Check:
   - **Android**: Register with Play Integrity
   - **iOS**: Register with App Attest
   - **Web**: Register with reCAPTCHA v3 (use your site key)

## Testing the Integration

### On Development (Android Emulator/Device)

1. **Build and run your app:**
```bash
flutter run
```

2. **Navigate to signup screen**
3. **Fill in the signup form**
4. **Click "Start Verification"** button
5. **You should see:**
   - A security verification dialog
   - Firebase may show a reCAPTCHA challenge if Play Integrity is unavailable
   - After verification, phone OTP flow begins

### Expected Behavior

✅ **Normal Flow:**
1. User clicks verification button
2. Security dialog appears → User clicks "Continue"
3. Firebase App Check validates in background
4. If successful, proceeds to phone verification
5. If App Check fails, Firebase shows reCAPTCHA challenge
6. User completes reCAPTCHA → Phone OTP sent

✅ **Status Indicators:**
The signup screen shows verification status:
- 🔵 Security Verification Completed ✓ (Blue badge)
- 🟢 Phone Number Verified ✓ (Green badge)
- 🟢 Membership Agreement Signed ✓ (Green badge)

## Troubleshooting

### Issue: "App Check token is null"

**Solution:**
- Ensure Firebase App Check is properly configured in Firebase Console
- Verify SHA-256 fingerprints are added for Android
- Check that Android Device Verification API is enabled

### Issue: reCAPTCHA shows every time

**Solution:**
- This is expected if Play Integrity is not set up
- Add your app to Play Console (even for internal testing)
- Configure Play Integrity in Firebase Console
- For development, reCAPTCHA fallback is normal behavior

### Issue: "verifyPhoneNumber failed"

**Solution:**
- Check Firebase Phone Authentication is enabled
- Verify Android/iOS app is registered in Firebase
- Ensure SHA-256 fingerprints match your keystore
- Check Firebase quota limits (10 SMS/day for free tier testing)

### Issue: Package resolution fails

**Solution:**
- Run `flutter pub get` again
- Clear Flutter cache: `flutter clean` then `flutter pub get`
- Check internet connection
- Verify `firebase_app_check` version is compatible with your Flutter SDK

## Code Structure

### RecaptchaService

Located in `lib/auth/services/recaptcha_service.dart`

**Key Methods:**
- `initializeAppCheck()` - Initialize Firebase App Check (called in main.dart)
- `verifyRecaptcha(context)` - Show verification dialog and verify
- `verifyAppCheck()` - Check if App Check token is valid
- `showVerificationInfo(context)` - Info dialog about verification

### Modified Signup Flow

Located in `lib/auth/view/combined_signup.dart`

**New State Variables:**
- `_recaptchaVerified` - Tracks if security verification is completed

**Updated Flow:**
1. Validate form fields
2. Verify reCAPTCHA/App Check
3. Send phone OTP
4. Verify OTP
5. Sign membership agreement
6. Complete signup with email/password

## Production Deployment

### Before Publishing:

1. ✅ **Update reCAPTCHA key** if needed (currently using provided key)
2. ✅ **Add release SHA-256** fingerprint to Firebase
3. ✅ **Configure Play Integrity** for production
4. ✅ **Set up App Check** enforcement in Firebase Console
5. ✅ **Test on real devices** (not just emulators)
6. ✅ **Remove test mode** from Firebase Auth settings

### Security Best Practices:

- ✅ App Check is enabled to prevent abuse
- ✅ reCAPTCHA provides fallback verification
- ✅ Phone OTP adds second layer of security
- ✅ User agreement ensures legal compliance
- ⚠️ Monitor Firebase App Check metrics in console
- ⚠️ Set up App Check enforcement policies

## Additional Resources

- [Firebase App Check Documentation](https://firebase.google.com/docs/app-check)
- [Firebase Phone Authentication](https://firebase.google.com/docs/auth/android/phone-auth)
- [Play Integrity API](https://developer.android.com/google/play/integrity)
- [reCAPTCHA Documentation](https://developers.google.com/recaptcha/docs/v3)

## Support

If you encounter issues:
1. Check Firebase Console logs
2. Enable debug logging: `FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(true)`
3. Review Android logcat: `adb logcat | grep -i "firebase"`
4. Check Flutter console for error messages

## Summary

✅ **What's Implemented:**
- Firebase App Check integration
- Automatic reCAPTCHA handling
- Platform-specific verification (Play Integrity/App Attest)
- User-friendly verification dialog
- Visual status indicators
- Graceful fallback to reCAPTCHA

✅ **What Happens Automatically:**
- Firebase handles reCAPTCHA when needed
- Play Integrity verifies on Android (when configured)
- App Attest verifies on iOS (when configured)
- reCAPTCHA v3 runs on web platform

🎉 **Your app is now protected against spam and abuse!**

