# Spec: User Password Reset

## Context

**Framework**: Flutter (Dart) + Firebase Auth + Cloud Firestore
**State Management**: Riverpod + fpdart (Either pattern)
**Architecture**: Use cases → Services → UI (Clean Architecture lite)
**Issue Tracker**: Bridza (local markdown, `.bridza/inbox.json`)

## Existing Auth Audit

| Feature | Status | Location | Notes |
|---------|--------|----------|-------|
| Email/password sign-in | ✅ Done | `auth_service.dart:23-38` | Returns `Either<AppError, UserCredential>` |
| Email/email sign-up | ✅ Done | `auth_service.dart:41-77` | Creates Firestore user doc |
| Sign-out | ✅ Done | `auth_service.dart:80-87` | |
| Send password reset email | ✅ Done | `auth_service.dart:90-99` | `sendPasswordResetEmail(String email)` |
| Forgot password dialog UI | ✅ Done | `features/auth/widgets/forget_password_dialog.dart` | Email-only input, success state |
| Login screen | ✅ Done | `features/auth/login_screen.dart` | Triggers forgot password dialog |
| Signup screen | ✅ Done | `features/auth/signup_screen.dart` | |
| Auth providers (Riverpod) | ✅ Done | `auth_provider.dart` | 5 providers defined |
| Auth use cases | ✅ Done | `use_cases/` | sign_in, sign_up, sign_out, send_password_reset |
| Error handling | ✅ Done | `app_error.dart` + `_handleAuthException` | Maps Firebase codes to user messages |
| Navigation extension | ✅ Done | `navigation_extension.dart` | `navigateTo`, `navigateToReplacing` |
| Auth flow integration test | ✅ Done | `test/integration/auth_flow_test.dart` | |
| Auth unit tests | ✅ Done | `test/unit/use_cases/`, `test/unit/services/` | |

**Conclusion**: Email/password auth fully exists. Password reset flow is incomplete but base is solid. This task is workable as a single feature (complete the reset flow), not a multi-feature epic.

## Problem

Password reset flow is incomplete. User can:
- ✅ Request reset email via `ForgotPasswordDialog`
- ❌ Cannot enter new password in-app
- ❌ No oobCode verification
- ❌ No password confirmation screen
- ❌ No deep link handling for Firebase reset email links

Currently user exits app to Firebase-hosted web page for password reset. Goal: keep user in-app.

## Goal

Complete password reset flow:
1. Request reset email (exists)
2. Receive email with oobCode link
3. App intercepts link via deep link / universal link
4. Verify oobCode, show email associated
5. User enters new password + confirmation
6. Password changed, navigate to login

## Approach: OOB Code Flow with Deep Links

Firebase password reset emails contain URL with `mode=resetPassword&oobCode=xxxxx`. App intercepts this URL, extracts oobCode, verifies it, then shows in-app reset screen.

## Design

### New Files

| File | Purpose |
|------|---------|
| `lib/core/auth/use_cases/verify_password_reset_code_use_case.dart` | Verify oobCode, return associated email |
| `lib/core/auth/use_cases/confirm_password_reset_use_case.dart` | Set new password with verified oobCode |
| `lib/features/auth/reset_password_screen.dart` | UI: email display, new password, confirm password, submit |
| `lib/core/navigation/deep_link_handler.dart` | Parse incoming URLs, extract oobCode, navigate |

### Modified Files

| File | Change |
|------|--------|
| `lib/core/auth/services/auth_service.dart` | Add `verifyPasswordResetCode(oobCode)` and `confirmPasswordReset(oobCode, newPassword)` |
| `lib/core/auth/providers/auth_provider.dart` | Add `verifyPasswordResetCodeUseCaseProvider`, `confirmPasswordResetUseCaseProvider` |
| `lib/core/config/app_config.dart` | Add `resetPasswordRedirectUrl` constant |
| `lib/features/app.dart` | Add `ResetPasswordScreen` route |
| `lib/main.dart` | Initialize deep link handler on startup |

### Auth Service Additions

```dart
// In auth_service.dart

/// Verify password reset code from email link
/// Returns the email associated with the oobCode
Future<Either<AppError, String>> verifyPasswordResetCode(String oobCode) async {
  try {
    final email = await _auth.verifyPasswordResetCode(oobCode);
    return Right(email);
  } on FirebaseAuthException catch (e) {
    return Left(AuthError(_handleAuthException(e)));
  } catch (e) {
    return Left(UnknownError('Failed to verify reset code: ${e.toString()}'));
  }
}

/// Confirm password reset with new password
Future<Either<AppError, void>> confirmPasswordReset({
  required String oobCode,
  required String newPassword,
}) async {
  try {
    await _auth.confirmPasswordReset(code: oobCode, newPassword: newPassword);
    return const Right(null);
  } on FirebaseAuthException catch (e) {
    return Left(AuthError(_handleAuthException(e)));
  } catch (e) {
    return Left(UnknownError('Failed to reset password: ${e.toString()}'));
  }
}
```

### Use Cases

```dart
// verify_password_reset_code_use_case.dart
class VerifyPasswordResetCodeUseCase {
  final AuthService _authService;

  VerifyPasswordResetCodeUseCase(this._authService);

  Future<Either<AppError, String>> execute(String oobCode) async {
    if (oobCode.trim().isEmpty) {
      return const Left(ValidationError('Reset code is required'));
    }
    return _authService.verifyPasswordResetCode(oobCode.trim());
  }
}

// confirm_password_reset_use_case.dart
class ConfirmPasswordResetUseCase {
  final AuthService _authService;

  ConfirmPasswordResetUseCase(this._authService);

  Future<Either<AppError, void>> execute({
    required String oobCode,
    required String newPassword,
  }) async {
    if (oobCode.trim().isEmpty) {
      return const Left(ValidationError('Reset code is required'));
    }
    if (newPassword.isEmpty) {
      return const Left(ValidationError('Password is required'));
    }
    if (newPassword.length < 6) {
      return const Left(ValidationError('Password must be at least 6 characters'));
    }
    return _authService.confirmPasswordReset(
      oobCode: oobCode.trim(),
      newPassword: newPassword,
    );
  }
}
```

### Reset Password Screen

**Route**: `MaterialPageRoute(builder: (_) => ResetPasswordScreen(oobCode: '...'))`

**Structure**:
- On init: call `verifyPasswordResetCode`, display loading state
- On success verify: show email, enable password fields
- On failed verify: show error, offer "Request new reset email" button
- Two password fields: "New Password" + "Confirm Password"
- Submit button: disabled until both fields match AND >= 6 chars
- On submit success: show snackbar, `navigateToReplacing(LoginScreen)`
- On submit error: show snackbar with error message

**UI Pattern**: Follow existing auth screen patterns (AppBar, SafeArea, SingleChildScrollView, theme colors, Lottie animation optional)

### Deep Link Handler

```dart
// deep_link_handler.dart
class DeepLinkHandler {
  final Ref ref;

  DeepLinkHandler(this.ref);

  /// Parse incoming URL and navigate to appropriate screen
  void handleUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    final mode = uri.queryParameters['mode'];
    final oobCode = uri.queryParameters['oobCode'];

    if (mode == 'resetPassword' && oobCode != null) {
      _navigateToResetPassword(oobCode);
    }
  }

  void _navigateToResetPassword(String oobCode) {
    // Use navigator key or context from app to push ResetPasswordScreen
  }
}
```

**Integration points**:
- `main.dart`: Initialize handler, listen for initial link (app opened from cold)
- `app.dart`: Configure route for `ResetPasswordScreen`

### Firebase Email Template URL Format

Default Firebase action URL:
```
https://productive-78c0e.firebaseapp.com/__/auth/action?mode=resetPassword&oobCode=XXXXX&lang=en
```

For deep linking to work, need to configure:
- Custom domain or Firebase Hosting URL as action URL in Firebase Console
- iOS: Associated Domains entitlement (`applinks:productive-78c0e.firebaseapp.com`)
- Android: `assetlinks.json` on Firebase Hosting domain
- Alternatively: use a custom domain with proper AASA/apple-app-site-association files

### Error Handling

Add to `_handleAuthException` in `auth_service.dart`:

| Firebase Error Code | User Message |
|---------------------|--------------|
| `expired-oob-code` | "This reset link has expired. Please request a new one." |
| `invalid-oob-code` | "Invalid reset link. Please request a new one." |

Existing error mappings to reuse:
| Firebase Error Code | User Message |
|---------------------|--------------|
| `weak-password` | "Password is too weak. Please choose a stronger password." |
| `user-disabled` | "This account has been disabled." |
| `network-request-failed` | "Network error. Check your connection." |

### Auth Provider Additions

```dart
// In auth_provider.dart

final verifyPasswordResetCodeUseCaseProvider = Provider<VerifyPasswordResetCodeUseCase>((ref) {
  final authService = ref.watch(authServiceProvider);
  return VerifyPasswordResetCodeUseCase(authService);
});

final confirmPasswordResetUseCaseProvider = Provider<ConfirmPasswordResetUseCase>((ref) {
  final authService = ref.watch(authServiceProvider);
  return ConfirmPasswordResetUseCase(authService);
});
```

## Security Considerations

- oobCode is single-use and expires (Firebase default: 1 hour)
- New password must be >= 6 chars (Firebase Auth minimum)
- Password fields obscured (obscuringText)
- No logging of passwords or oobCodes
- After successful reset, user must re-authenticate (navigate to login)
- Rate limiting handled by Firebase (too-many-requests error)

## Testing Strategy

### Unit Tests
- `verify_password_reset_code_use_case_test.dart`: valid code, expired code, invalid code, empty code
- `confirm_password_reset_use_case_test.dart`: valid reset, weak password, expired code, invalid code, empty password, password < 6 chars

### Widget Tests
- `reset_password_screen_test.dart`: 
  - Verify code success → show email, enable fields
  - Verify code failure → show error, show "request new" button
  - Password match validation
  - Submit success → navigation to login
  - Submit failure → error snackbar

### Integration Tests
- Update `auth_flow_test.dart` or create new test covering full reset flow (if possible without real email)

### Existing Tests
- All existing auth tests must still pass
- No regression in login/signup/sign-out flows

## Firebase Console Configuration (Manual, Documented)

Steps required in Firebase Console (not coded, but documented in PR description or separate doc):
1. Authentication → Templates → Password reset → Customize
2. Set "Action URL" to app's deep link URL
3. iOS: Add Associated Domains capability with `applinks:` prefix
4. Android: Configure intent filters in `AndroidManifest.xml` for the action URL domain
5. Test: send reset email, click link, verify app opens to reset screen

## Dependencies

No new packages required. Uses existing:
- `firebase_auth` (verifyPasswordResetCode, confirmPasswordReset methods)
- `flutter_riverpod` (state management)
- `fpdart` (Either pattern)
- `flutter` (navigation, UI)
