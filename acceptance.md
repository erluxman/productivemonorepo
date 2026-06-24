# Acceptance Criteria: User Password Reset

## AC-1: Existing Auth Verified (Prerequisites)

- [x] Email/password sign-in exists and works (`auth_service.dart:23-38`)
- [x] Email/password sign-up exists and works (`auth_service.dart:41-77`)
- [x] Sign-out exists and works (`auth_service.dart:80-87`)
- [x] Send password reset email exists and works (`auth_service.dart:90-99`)
- [x] Forgot password dialog UI exists (`features/auth/widgets/forget_password_dialog.dart`)
- [x] Login screen triggers forgot password dialog (`login_screen.dart:97-131`)
- [x] Auth use cases have corresponding unit tests (`test/unit/use_cases/`)
- [x] Auth flow integration test exists (`test/integration/auth_flow_test.dart`)
- [x] Riverpod providers defined for all existing use cases (`auth_provider.dart`)

**Status**: Base auth confirmed. Task is workable as single feature (complete reset flow).

## AC-2: Auth Service Password Reset Methods

- [ ] `auth_service.dart` has `verifyPasswordResetCode(String oobCode)` method
- [ ] `verifyPasswordResetCode` returns `Either<AppError, String>` (email on success)
- [ ] `auth_service.dart` has `confirmPasswordReset({required String oobCode, required String newPassword})` method
- [ ] `confirmPasswordReset` returns `Either<AppError, void>`
- [ ] Both methods wrap Firebase calls in try/catch, map FirebaseAuthException via `_handleAuthException`
- [ ] `_handleAuthException` handles `expired-oob-code` → "This reset link has expired. Please request a new one."
- [ ] `_handleAuthException` handles `invalid-oob-code` → "Invalid reset link. Please request a new one."
- [ ] Unknown exceptions wrapped in `UnknownError` with descriptive message

## AC-3: Verify Password Reset Code Use Case

- [ ] `lib/core/auth/use_cases/verify_password_reset_code_use_case.dart` exists
- [ ] Class `VerifyPasswordResetCodeUseCase` with `AuthService` dependency
- [ ] `execute(String oobCode)` method returns `Future<Either<AppError, String>>`
- [ ] Validates oobCode not empty/whitespace → returns `ValidationError`
- [ ] Trims oobCode before passing to service
- [ ] Unit test: valid oobCode → returns email
- [ ] Unit test: empty oobCode → returns ValidationError
- [ ] Unit test: expired oobCode → returns AuthError with expired message
- [ ] Unit test: invalid oobCode → returns AuthError with invalid message
- [ ] Provider added to `auth_provider.dart` as `verifyPasswordResetCodeUseCaseProvider`

## AC-4: Confirm Password Reset Use Case

- [ ] `lib/core/auth/use_cases/confirm_password_reset_use_case.dart` exists
- [ ] Class `ConfirmPasswordResetUseCase` with `AuthService` dependency
- [ ] `execute({required String oobCode, required String newPassword})` returns `Future<Either<AppError, void>>`
- [ ] Validates oobCode not empty → returns `ValidationError`
- [ ] Validates newPassword not empty → returns `ValidationError`
- [ ] Validates newPassword length >= 6 → returns `ValidationError`
- [ ] Trims oobCode before passing to service
- [ ] Unit test: valid oobCode + valid password → returns Right(null)
- [ ] Unit test: empty oobCode → returns ValidationError
- [ ] Unit test: empty password → returns ValidationError
- [ ] Unit test: password < 6 chars → returns ValidationError
- [ ] Unit test: expired oobCode → returns AuthError
- [ ] Unit test: weak password (Firebase rejection) → returns AuthError
- [ ] Provider added to `auth_provider.dart` as `confirmPasswordResetUseCaseProvider`

## AC-5: Reset Password Screen

- [ ] `lib/features/auth/reset_password_screen.dart` exists
- [ ] `ResetPasswordScreen` widget accepts `oobCode` as required constructor parameter
- [ ] Screen is StatefulWidget (needs loading state, form state)
- [ ] On init: calls `verifyPasswordResetCode` via use case provider
- [ ] Shows loading indicator while verifying code
- [ ] On verify success: displays email associated with reset code
- [ ] On verify failure: displays error message, shows "Request New Reset Email" button
- [ ] "New Password" field: obscured text, >= 6 chars validation
- [ ] "Confirm Password" field: obscured text
- [ ] Submit button disabled until: both fields non-empty, passwords match, both >= 6 chars
- [ ] On submit: calls `confirmPasswordReset`, shows loading state
- [ ] On submit success: shows success snackbar, `navigateToReplacing(LoginScreen)`
- [ ] On submit error: shows error snackbar with message from `AppError`
- [ ] Follows existing UI patterns: AppBar, SafeArea, SingleChildScrollView, theme colors
- [ ] Uses existing `password_field.dart` widget if applicable
- [ ] Uses `navigation_extension.dart` for navigation
- [ ] Widget test: verify success → shows email, enables form
- [ ] Widget test: verify failure → shows error, shows "request new" button
- [ ] Widget test: password mismatch → submit button disabled
- [ ] Widget test: weak password → submit button disabled
- [ ] Widget test: valid flow → success snackbar, navigates to login

## AC-6: Deep Link Handling

- [ ] `lib/core/navigation/deep_link_handler.dart` exists
- [ ] `DeepLinkHandler` class with `handleUrl(String url)` method
- [ ] Parses URL using `Uri.tryParse`, handles malformed URLs gracefully (no crash)
- [ ] Extracts `mode` query parameter
- [ ] Extracts `oobCode` query parameter
- [ ] When `mode == 'resetPassword'` and `oobCode != null`: navigates to `ResetPasswordScreen`
- [ ] Handles Firebase action URL format: `?mode=resetPassword&oobCode=xxxxx`
- [ ] Handles custom deep link format: `productive://reset-password?oobCode=xxxxx`
- [ ] Integrated in `main.dart`: listens for initial link on app startup (cold start)
- [ ] Integrated in `app.dart` or `main.dart`: listens for links while app is running (warm start)
- [ ] Unit test: valid reset URL with oobCode → extracts code
- [ ] Unit test: URL with missing oobCode → no navigation
- [ ] Unit test: URL with wrong mode → no navigation
- [ ] Unit test: malformed URL → no crash, no navigation

## AC-7: App Configuration

- [ ] `lib/core/config/app_config.dart` has `resetPasswordRedirectUrl` constant
- [ ] URL points to Firebase action URL or custom deep link domain
- [ ] Used in forgot password dialog success message or email template configuration note

## AC-8: Firebase Configuration Documented

- [ ] PR description or separate doc includes Firebase Console setup steps:
  - Enable password reset email template customization
  - Set Action URL to app's deep link URL
  - iOS: Associated Domains configuration steps
  - Android: intent filter + assetlinks.json configuration steps
  - Testing instructions (send reset email, click link, verify app opens)

## AC-9: Error Handling

- [ ] All Firebase auth error codes for reset flow mapped in `_handleAuthException`:
  - `expired-oob-code` → "This reset link has expired. Please request a new one."
  - `invalid-oob-code` → "Invalid reset link. Please request a new one."
  - `weak-password` → "Password is too weak. Please choose a stronger password." (exists)
  - `user-disabled` → "This account has been disabled." (exists)
  - `network-request-failed` → "Network error. Check your connection." (exists)
- [ ] Error messages displayed to user via SnackBar (consistent with login screen)
- [ ] No unhandled exceptions in password reset flow
- [ ] Loading state resets on error (button re-enabled, spinner hidden)

## AC-10: Existing Tests Still Pass

- [ ] `flutter test` passes with no failures
- [ ] All existing auth unit tests pass (`test/unit/use_cases/sign_*_test.dart`, `test/unit/services/auth_service_test.dart`)
- [ ] Auth flow integration test passes (`test/integration/auth_flow_test.dart`)
- [ ] Widget tests for auth fields pass (`test/widget/auth/email_field_test.dart`, `test/widget/auth/password_field_test.dart`)
- [ ] No regression in login/signup/sign-out flows
- [ ] `dart analyze` passes with no errors
- [ ] `dart format` applied to all new/modified files

## AC-11: Navigation Flow

- [ ] Login screen → "Forgot Password?" → ForgotPasswordDialog → success → dialog closes (unchanged)
- [ ] User receives email → clicks link → app opens to ResetPasswordScreen (deep link)
- [ ] ResetPasswordScreen → success → navigates to LoginScreen via `pushReplacement`
- [ ] Back button from ResetPasswordScreen does not return to previous screen (pushReplacement used)
- [ ] No orphaned navigation states

## Definition of Done

- [ ] All ACs 2-11 checked off
- [ ] Code follows existing patterns: Riverpod providers, use cases, Either pattern, navigation extension
- [ ] No new dependencies added (uses existing `firebase_auth`, `flutter_riverpod`, `fpdart`)
- [ ] `dart analyze` passes with no errors or warnings
- [ ] `dart format` applied to all new/modified files
- [ ] No TODO comments in new code
- [ ] No hardcoded URLs or sensitive data
- [ ] No logging of passwords or oobCodes
- [ ] PR description includes testing instructions and Firebase setup steps
