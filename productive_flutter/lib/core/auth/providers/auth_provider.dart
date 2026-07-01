import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';
import '../use_cases/sign_in_use_case.dart';
import '../use_cases/sign_out_use_case.dart';
import '../use_cases/sign_up_use_case.dart';
import '../use_cases/send_password_reset_use_case.dart';
import '../use_cases/verify_password_reset_code_use_case.dart';
import '../use_cases/confirm_password_reset_use_case.dart';

/// Auth service provider
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

/// Auth state provider - streams auth state changes
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

/// Sign in use case provider
final signInUseCaseProvider = Provider<SignInUseCase>((ref) {
  final authService = ref.watch(authServiceProvider);
  return SignInUseCase(authService);
});

/// Sign up use case provider
final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) {
  final authService = ref.watch(authServiceProvider);
  return SignUpUseCase(authService);
});

/// Sign out use case provider
final signOutUseCaseProvider = Provider<SignOutUseCase>((ref) {
  final authService = ref.watch(authServiceProvider);
  return SignOutUseCase(authService);
});

/// Send password reset use case provider
final sendPasswordResetUseCaseProvider = Provider<SendPasswordResetUseCase>((ref) {
  final authService = ref.watch(authServiceProvider);
  return SendPasswordResetUseCase(authService);
});

/// Verify password reset code use case provider
final verifyPasswordResetCodeUseCaseProvider =
    Provider<VerifyPasswordResetCodeUseCase>((ref) {
  final authService = ref.watch(authServiceProvider);
  return VerifyPasswordResetCodeUseCase(authService);
});

/// Confirm password reset use case provider
final confirmPasswordResetUseCaseProvider =
    Provider<ConfirmPasswordResetUseCase>((ref) {
  final authService = ref.watch(authServiceProvider);
  return ConfirmPasswordResetUseCase(authService);
});

