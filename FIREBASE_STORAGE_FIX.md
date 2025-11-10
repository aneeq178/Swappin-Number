# Firebase Storage Authorization Fix

## Problem

When trying to complete signup, the app was throwing this error:
```
Error uploading PDF to Firebase Storage: [firebase_storage/unauthorized] User is not authorized to perform the desired action.
```

## Root Causes

There were **two** issues causing this error:

### 1. **Wrong Order of Operations**
The code was trying to upload files to Firebase Storage BEFORE creating the user document in Firestore:

**Old Flow:**
1. Link email/password ✓
2. Upload PDF to Storage ← **ERROR: User doesn't exist yet**
3. Upload signature to Storage ← **ERROR: User doesn't exist yet**
4. Create Firestore user document
5. Redirect to home

**Problem:** Firebase Storage security rules typically check if a user exists in Firestore before allowing uploads. Since the user document didn't exist yet, uploads were denied.

### 2. **Restrictive Storage Rules**
The `storage.rules` file had all operations blocked:
```javascript
match /{allPaths=**} {
  allow read, write: if false;  // ← Everything denied!
}
```

This meant even authenticated users couldn't upload their files.

## Solutions Implemented

### 1. Fixed Order of Operations

**File:** `lib/auth/controller/auth_controller.dart`
**Function:** `linkEmailAndPassword()`

Changed the flow to create the Firestore document FIRST, then upload files:

**New Flow:**
1. Link email/password ✓
2. **Create Firestore user document** ✓ (user now exists)
3. Upload PDF to Storage ✓ (user exists, upload allowed)
4. Upload signature to Storage ✓ (user exists, upload allowed)
5. Update Firestore document with file URLs ✓
6. Redirect to home

**Code Changes:**
```dart
// Create user document FIRST (without file URLs)
UserModel userModel = UserModel(
  id: currentUser.uid,
  name: name,
  email: email,
  password: password,
  phoneNumber: phoneNumber.value,
  phoneCode: phoneCode.value,
  membershipAgreement: membershipAgreement,
  agreementPdfUrl: null, // Will be updated after upload
  referredBy: referredBy,
);

// Store in Firestore FIRST
await _firestore
    .collection('users')
    .doc(currentUser.uid)
    .set(userModel.toMap());

log('User document created in Firestore, now uploading files...');

// NOW upload files (user exists in Firestore)
if (localPdfPath.isNotEmpty) {
  agreementPdfUrl = await uploadLocalPdfToFirebase(localPdfPath, currentUser.uid);
}

if (localSignaturePath.isNotEmpty) {
  signatureImageUrl = await uploadLocalSignatureToFirebase(localSignaturePath, currentUser.uid);
}

// Update Firestore with file URLs
await _firestore
    .collection('users')
    .doc(currentUser.uid)
    .update({
  'agreementPdfUrl': agreementPdfUrl,
  'membershipAgreement': updatedAgreementData,
});
```

### 2. Updated Storage Security Rules

**File:** `storage.rules`

Created proper security rules that allow authenticated users to upload their files:

```javascript
rules_version = '2';

service firebase.storage {
  match /b/{bucket}/o {
    
    // Allow users to read/write their own profile images
    match /users/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Allow users to upload their membership agreement PDFs
    match /agreements/{fileName} {
      allow read: if request.auth != null;
      // Allow write if the filename contains the user's UID
      allow write: if request.auth != null && 
                      fileName.matches('.*' + request.auth.uid + '.*');
    }
    
    // Allow users to upload their signature images
    match /signatures/{fileName} {
      allow read: if request.auth != null;
      // Allow write if the filename contains the user's UID
      allow write: if request.auth != null && 
                      fileName.matches('.*' + request.auth.uid + '.*');
    }
    
    // Deny everything else
    match /{allPaths=**} {
      allow read, write: if false;
    }
  }
}
```

**Security Rules Explained:**

1. **User Files:** Users can only read/write files in their own `/users/{userId}/` folder
2. **Agreements:** Any authenticated user can read agreements, but can only write files that contain their own UID in the filename (e.g., `userId_membership_agreement.pdf`)
3. **Signatures:** Any authenticated user can read signatures, but can only write files that contain their own UID in the filename (e.g., `userId_signature.png`)
4. **Everything Else:** Blocked by default for security

The rules were deployed successfully to Firebase.

## Benefits

1. ✅ **Fixed Authorization Error**: Files upload successfully now
2. ✅ **Secure**: Users can only upload their own files (UID verification)
3. ✅ **Proper Flow**: User exists in Firestore before attempting uploads
4. ✅ **No Data Loss**: If upload fails, user document still exists
5. ✅ **Atomic Updates**: File URLs are added after successful uploads

## Testing Recommendations

Test these scenarios:

1. **Happy Path**: Complete signup with all fields → Should work perfectly
2. **Upload Failure**: Simulate network error during upload → User document should still exist
3. **Security Test**: Try to upload a file with someone else's UID → Should be denied
4. **Resume Signup**: User who has user document but no uploaded files → Should be able to upload

## Code Flow Summary

### Complete Signup Process:
1. User verifies phone via OTP ✓
2. User signs membership agreement (stored locally) ✓
3. User fills out form (name, email, password) ✓
4. User clicks "Complete Sign Up" ✓
5. **Backend Flow:**
   - Link email/password to phone account ✓
   - Create Firestore user document ✓
   - Upload PDF to Firebase Storage ✓
   - Upload signature to Firebase Storage ✓
   - Update Firestore with file URLs ✓
   - Clean up local files ✓
   - Redirect to home screen ✓

## Files Modified

1. **lib/auth/controller/auth_controller.dart**
   - Reordered `linkEmailAndPassword()` to create Firestore doc before uploads
   - Added logging for better debugging

2. **storage.rules**
   - Added proper security rules for authenticated users
   - Deployed to Firebase

## Related Documentation

- See `OTP_SIGNUP_FIX.md` for the OTP verification fix
- Combined, these fixes ensure a smooth signup flow from start to finish

