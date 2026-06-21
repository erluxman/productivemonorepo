# Acceptance Criteria: User Password Reset

## AC-1: Existing Auth Verified

- [x] Email/password sign-in exists and works (`auth_service.dart:23-38`)
- [x] Email/password sign-up exists and works (`sign_up_use_case.dart`)
- [x] Sign-out exists and works (`sign_out_use_case.dart`)
- [x] Send password reset email exists and works (`send_password_reset_use_case.dart`)
- [x] Forgot password dialog UI exists (`forget_password_dialog.dart`)
- [x] All auth use cases have corresponding unit tests
- [x] Auth flow integration test exists

**Status**: Base auth features confirmed present. Task is workable as a single feature (completing the reset flow), not a multi-feature epic.

## AC-2: Password Reset Code Verification

- [ ] `auth_service.dart` has `verifyPasswordResetCode(String oobCode)` method
- [ ] Returns `Either<AppError, String>` (email on success)
- [ ] Maps Firebase errors to `AppError` types
- [ ] `VerifyPasswordResetCodeUseCase` exists with validation (oobCode not empty)
- [ ] Unit test covers: valid code, expired code, invalid code, empty code
- [ ] Provider added to `auth_provider.dart`

## AC-3: Password Reset Confirmation

- [ ] `auth_service.dart` has `confirmPasswordReset(String oobCode, String newPassword)` method
- [ ] Returns `Either<AppError, void>`
- [ ] Maps Firebase errors to `AppError` types
- [ ] `ConfirmPasswordResetUseCase` exists with validation (oobCode not empty, password >= 6 chars)
- [ ] Unit test covers: valid reset, weak password, expired code, invalid code, password mismatch
- [ ] Provider added to `auth_provider.dart`

## AC-4: Reset Password Screen

- [ ] `reset_password_screen.dart` exists
- [ ] Accepts `oobCode` as constructor parameter
- [ ] On init, calls `verifyPasswordResetCode` and displays associated email
- [ ] Shows "New Password" field (obscured, >= 6 chars validation)
- [ ] Shows "Confirm Password" field (obscured)
- [ ] Submit button disabled until: both fields filled, passwords match, >= 6 chars
- [ ] On submit: calls `confirmPasswordReset`, shows loading state
- [ ] On success: shows success message, navigates to LoginScreen via `pushReplacement`
- [ ] On error: displays error message from `AppError`
- [ ] Follows existing UI patterns (same theme, same form field widgets)
- [ ] Widget test covers: valid reset flow, password mismatch, weak password

## AC-5: Deep Link Handling

- [ ] `deep_link_handler.dart` exists
- [ ] Parses `oobCode` from incoming URL query parameter
- [ ] Handles URL format: `?mode=resetPassword&oobCode=xxxxx`
- [ ] Navigates to `ResetPasswordScreen` with extracted `oobCode`
- [ ] Handles malformed URLs gracefully (no crash, logs warning)
- [ ] Integrated in `main.dart` or `app.dart` on app startup
- [ ] Unit test covers: valid URL, missing oobCode, wrong mode, malformed URL

## AC-6: Firebase Configuration Documented

- [ ] `docs/firebase-password-reset-setup.md` exists with steps:
  - Enable custom email template in Firebase Console
  - Set Action URL to app deep link
  - iOS: Associated Domains configuration
  - Android: assetlinks.json configuration
  - Testing instructions

## AC-7: Error Handling

- [ ] All Firebase auth error codes mapped in `_handleAuthException`:
  - `expired-oob-code` → user-friendly message
  - `invalid-oob-code` → user-friendly message
  - `weak-password` → user-friendly message
  - `user-disabled` → user-friendly message
  - `network-request-failed` → user-friendly message
- [ ] Error messages match spec.md error table
- [ ] Errors displayed in UI (snackbar or inline)
- [ ] No unhandled exceptions in password reset flow

## AC-8: Existing Tests Still Pass

- [ ] All existing auth unit tests pass
- [ ] Auth flow integration test passes
- [ ] Widget tests for auth fields pass
- [ ] Golden tests pass (if reset screen included)
- [ ] No regression in login/signup/sign-out flows

## AC-9: Navigation

- [ ] Forgot password dialog → success → user clicks email link → app opens to reset screen (deep link)
- [ ] Reset screen → success → navigates to login screen (pushReplacement)
- [ ] Login screen → still has "Forgot Password?" link (unchanged)
- [ ] No orphaned navigation states (back button from reset screen goes to login, not splash)

## Definition of Done

- [ ] All ACs 2-9 checked
- [ ] Code follows existing patterns (Riverpod providers, use cases, Either pattern, navigation extension)
- [ ] No new dependencies added (uses existing `firebase_auth`, `flutter_riverpod`, `fpdart`)
- [ ] Lint passes (`dart analyze`, `dart format`)
- [ ] No TODO comments in new code
- [ ] PR description includes testing instructions
