# Spec: User Password Reset

## Context

**Framework**: Flutter (Dart) + Firebase Auth + Cloud Firestore
**State Management**: Riverpod + fpdart (Either pattern)
**Existing Auth**: Email/password sign-in, sign-up, sign-out — fully implemented via Firebase Auth SDK

## Current State (What Exists)

| Component | Status | Location |
|-----------|--------|----------|
| Email/password sign-in | ✅ Done | `lib/core/auth/services/auth_service.dart` |
| Email/password sign-up | ✅ Done | `lib/core/auth/use_cases/sign_up_use_case.dart` |
| Sign-out | ✅ Done | `lib/core/auth/use_cases/sign_out_use_case.dart` |
| Send password reset email | ✅ Done | `lib/core/auth/use_cases/send_password_reset_use_case.dart` |
| Forgot password dialog UI | ✅ Done | `lib/features/auth/widgets/forget_password_dialog.dart` |
| Password reset token verification | ❌ Missing | — |
| New password entry screen | ❌ Missing | — |
| `confirmPasswordReset` | ❌ Missing | — |
| `verifyPasswordResetCode` | ❌ Missing | — |

## Problem

Password reset flow is incomplete. User can request a reset email but cannot enter a new password in-app. Currently relies entirely on Firebase's default email-link flow, which sends the user out of the app to a web page.

## Goal

Complete the password reset flow so a user can:
1. Request a reset email (already exists)
2. Receive a reset code/link
3. Enter a new password in-app
4. Confirm the password is changed

## Approach: Custom Email Template + In-App Reset Screen

Firebase supports two password reset flows:
- **Email link** (default): Firebase sends a link, user opens in browser, resets password on Firebase-hosted page
- **OOB code (out-of-band)**: Firebase sends a code/link with `oobCode`, app intercepts via deep link, verifies code, user sets new password in-app

We implement the **OOB code flow** with a custom email template and deep link handling.

## Design

### New Files

| File | Purpose |
|------|---------|
| `lib/core/auth/use_cases/verify_password_reset_code_use_case.dart` | Verify the oobCode from email link |
| `lib/core/auth/use_cases/confirm_password_reset_use_case.dart` | Set new password with verified oobCode |
| `lib/features/auth/reset_password_screen.dart` | UI screen: enter new password + confirm |
| `lib/core/navigation/deep_link_handler.dart` | Handle incoming password reset deep links |

### Modified Files

| File | Change |
|------|--------|
| `lib/core/auth/services/auth_service.dart` | Add `verifyPasswordResetCode(oobCode)` and `confirmPasswordReset(oobCode, newPassword)` methods |
| `lib/core/auth/providers/auth_provider.dart` | Add providers for `verifyPasswordResetCodeUseCaseProvider` and `confirmPasswordResetUseCaseProvider` |
| `lib/features/auth/login_screen.dart` | No change (already triggers forgot password dialog) |
| `lib/features/auth/widgets/forget_password_dialog.dart` | Update success message to mention "check email and use the link to reset" |
| `lib/core/config/app_config.dart` | Add reset password redirect URL config |
| `lib/main.dart` | Initialize Firebase Dynamic Links / App Links handler |
| `lib/features/app.dart` | Add route for `ResetPasswordScreen` |

### Auth Service Additions

```dart
// In auth_service.dart
Future<Either<AppError, String>> verifyPasswordResetCode(String oobCode) {
  // Calls _auth.verifyPasswordResetCode(oobCode)
  // Returns the email associated with the reset code
}

Future<Either<AppError, void>> confirmPasswordReset(String oobCode, String newPassword) {
  // Calls _auth.confirmPasswordReset(code: oobCode, newPassword: newPassword)
  // On success, user's password is changed
}
```

### Use Cases

```dart
// verify_password_reset_code_use_case.dart
class VerifyPasswordResetCodeUseCase {
  Either<AppError, String> call(String oobCode) async {
    // Validate oobCode not empty
    // Call auth service
    // Return email or error
  }
}

// confirm_password_reset_use_case.dart
class ConfirmPasswordResetUseCase {
  Either<AppError, void> call(String oobCode, String newPassword) async {
    // Validate oobCode not empty
    // Validate newPassword not empty, >= 6 chars
    // Call auth service
    // Return void or error
  }
}
```

### Reset Password Screen

- Deep link entry: `productive://reset-password?oobCode=xxxxx`
- Shows email associated with reset (from verify step)
- Two password fields: "New Password" + "Confirm Password"
- Submit button disabled until both fields match and >= 6 chars
- On success: show success message, navigate to LoginScreen
- On error: show error message (expired code, weak password, etc.)

### Deep Link Handling

- Configure Firebase Dynamic Links / Flutter App Links
- Action URL in password reset email template: `https://productive-78c0e.firebaseapp.com/__/auth/action?mode=resetPassword&oobCode=xxxxx`
- App intercepts this URL, extracts `oobCode`, navigates to `ResetPasswordScreen`
- Fallback: if deep link not configured, provide manual code entry option in dialog

### Firebase Console Configuration

Required in Firebase Console (documented, not coded):
1. Enable password reset email template customization
2. Set "Action URL" to app's deep link URL
3. Configure associated domains (iOS) / assetlinks.json (Android)

## Error Handling

| Error Code | User Message |
|------------|-------------|
| `expired-oob-code` | "This reset link has expired. Please request a new one." |
| `invalid-oob-code` | "Invalid reset link. Please request a new one." |
| `weak-password` | "Password must be at least 6 characters." |
| `user-disabled` | "This account has been disabled." |
| `network-request-failed` | "Network error. Check your connection." |

## Security Considerations

- oobCode is single-use and expires (Firebase default: 1 hour)
- New password must be >= 6 chars (Firebase Auth constraint)
- Password fields are obscured
- No logging of passwords or oobCodes
- After successful reset, user should re-authenticate (navigate to login)
