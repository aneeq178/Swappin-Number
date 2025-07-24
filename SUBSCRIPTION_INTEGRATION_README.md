# Subscription Integration Documentation

## Overview
This document describes the new subscription payment integration that uses Authorize.Net for payment processing and a custom backend API for subscription management.

## Components Implemented

### 1. SubscriptionController (`lib/stripe/controller/subscription_controller.dart`)
- Handles the two-step payment process
- Fetches subscription plans from Firebase
- Processes payment tokens and subscription creation
- Updates user Firebase documents with subscription information

### 2. NewSubscriptionScreen (`lib/stripe/view/new_subscription_screen.dart`)
- User interface for subscription selection and payment
- Plan selection from Firebase plans collection
- Credit card information input
- Form validation and terms acceptance

### 3. Environment Configuration (`lib/constants/environment.dart`)
- Centralized configuration for API credentials
- Secure storage of sensitive information
- Easy environment switching between development and production

## API Integration

### First API Call: Authorize.Net Payment Token Creation
```
POST https://api2.authorize.net/xml/v1/request.api

Payload:
{
  "securePaymentContainerRequest": {
    "merchantAuthentication": {
      "name": "API_KEY_FROM_ENV",
      "clientKey": "CLIENT_KEY_FROM_ENV"
    },
    "data": {
      "type": "TOKEN",
      "id": "generated_token_id",
      "token": {
        "cardNumber": "user_card_number",
        "expirationDate": "MMYYYY",
        "cardCode": "cvv"
      }
    }
  }
}

Response:
{
  "opaqueData": {
    "dataDescriptor": "COMMON.ACCEPT.INAPP.PAYMENT",
    "dataValue": "encrypted_payment_data"
  }
}
```

### Second API Call: Subscription Creation
```
POST https://api-xmoaqn3sna-uc.a.run.app/create-subscription

Headers:
{
  "Content-Type": "application/json",
  "Authorization": "Bearer firebase_auth_token"
}

Payload:
{
  "planId": "firebase_plan_document_id",
  "opaqueData": {
    "dataDescriptor": "from_first_api_response",
    "dataValue": "from_first_api_response"
  },
  "customer": {
    "firstName": "user_first_name",
    "lastName": "user_last_name",
    "email": "user_email",
    "userId": "firebase_user_id"
  }
}

Response:
{
  "message": "Subscription created successfully.",
  "subscriptionId": "subscription_id"
}
```

## Firebase Integration

### Plans Collection Structure
```javascript
plans: {
  document_id: {
    description: "Month",
    interval: {
      length: 1,
      units: "months"
    },
    price: 97,
    totalOccurences: 12
  }
}
```

### User Document Updates
After successful subscription creation, the user document is updated with:
```javascript
{
  subscriptionId: "from_api_response",
  subscriptionType: "plan_description",
  subscriptionStart: "current_iso_date",
  planId: "firebase_plan_id",
  isSubscribedWithCourses: true,
  isSubscribed: true,
  autoRenew: true,
  subscriptionStatus: "ACTIVE"
}
```

## Navigation Flow

1. User navigates to MembershipScreen (`lib/stripe/view/subscription_screen.dart`)
2. Selects a plan (Monthly or Annual)
3. Navigates to NewSubscriptionScreen
4. Selects specific plan from Firebase plans collection
5. Enters payment information
6. Processes subscription (two-step API calls)
7. Updates user Firebase document
8. Redirects to main navigation

## Security Features

- API credentials stored in environment configuration
- Firebase authentication token required for subscription API
- Input validation for all form fields
- Email format validation
- Card number and CVV validation
- Terms and conditions acceptance required
- Secure token-based payment processing
- Automatic token refresh and fallback to SharedPreferences

## Error Handling

- Network error handling with user-friendly messages
- Authentication token validation and refresh
- Input validation with specific error messages
- API response validation with proper error message parsing
- Firebase operation error handling
- Loading states during API calls
- 401 Unauthorized error handling with login prompts
- 400 Bad Request error handling with specific error messages
- Proper error message extraction from API response bodies
- Clean error display without technical details

## Usage

### For Developers
1. Ensure Firebase plans collection is properly configured
2. Update environment credentials if needed
3. Test with valid test card numbers
4. Verify Firebase security rules allow user document updates

### For Users
1. Navigate to subscription screen
2. Select desired plan
3. Fill in payment information
4. Accept terms and conditions
5. Complete subscription process

## Dependencies Added

- Uses existing `http` package for API calls
- Uses existing `cloud_firestore` for Firebase operations
- Uses existing `firebase_auth` for user authentication
- Uses existing `get` package for state management

## Testing

To test the integration:
1. Use test card numbers provided by Authorize.Net
2. Verify Firebase plans collection has valid data
3. Check that API endpoints are accessible
4. Ensure user has proper authentication
5. Verify subscription flow completes successfully

## Notes

- The integration maintains compatibility with existing payment flows
- Error handling provides user-friendly feedback
- The subscription controller is registered globally for easy access
- All sensitive data is stored in environment configuration
- The UI follows the existing app design patterns 