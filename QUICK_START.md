# Quick Start - Use New Combined Signup

## The Fastest Way to Integrate

### Step 1: Update Onboarding Screen
Open: `lib/onboarding_screens/on_boarding.dart`

**Add this import at the top:**
```dart
import 'package:swappin_numbers/auth/view/combined_signup.dart';
```

**Find and replace (2 locations):**

Location 1 (around line 95):
```dart
// BEFORE:
builder: (context) => SignUpScreen(),

// AFTER:
builder: (context) => const CombinedSignUpScreen(),
```

Location 2 (around line 308):
```dart
// BEFORE:
builder: (context) => SignUpScreen(),

// AFTER:
builder: (context) => const CombinedSignUpScreen(),
```

### Step 2: Test
Run the app and test the new signup flow:
1. Fill in name, email, password, phone
2. Sign membership agreement
3. Accept terms
4. Click "Sign Up"
5. Enter OTP in modal
6. Complete signup

## That's It! 🎉

The new combined signup screen is now active with:
- ✅ All fields in one screen
- ✅ OTP modal instead of separate screen
- ✅ Proper loading indicators
- ✅ Better validation
- ✅ Same design as before

## Optional: Update Other References

If you want to replace SignUpScreen everywhere:

**Check these files:**
- `lib/auth/view/login_phone.dart`
- `lib/auth/view/login_email.dart`

**Search for:** `SignUpScreen()`
**Replace with:** `CombinedSignUpScreen()`
**Don't forget to add the import!**

## Rollback (if needed)

Simply reverse the changes - change `CombinedSignUpScreen` back to `SignUpScreen`.
The old flow is still intact and functional.

---

For more details, see:
- `SIGNUP_CHANGES_SUMMARY.md` - Full overview
- `SIGNUP_INTEGRATION_GUIDE.md` - Detailed guide

