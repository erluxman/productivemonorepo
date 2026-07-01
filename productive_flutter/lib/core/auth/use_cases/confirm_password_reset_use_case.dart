import 'package:fpdart/fpdart.dart';

import '../../errors/app_error.dart';
import '../services/auth_service.dart';

/// Use case for confirming a password reset with a new password
/// Following cursor rules: Use cases return Either<AppError, T>
class ConfirmPasswordResetUseCase {
  final AuthService _authService;

  ConfirmPasswordResetUseCase(this._authService);

  Future<Either<AppError, void>> execute({
    required String oobCode,
    required String newPassword,
  }) async {
    // Validation
    if (oobCode.trim().isEmpty) {
      return const Left(ValidationError('Reset code is required'));
    }
    if (newPassword.isEmpty) {
      return const Left(ValidationError('Password is required'));
    }
    if (newPassword.length < 6) {
      return const Left(
        ValidationError('Password must be at least 6 characters'),
      );
    }

    // Delegate to service
    return _authService.confirmPasswordReset(
      oobCode: oobCode.trim(),
      newPassword: newPassword,
    );
  }
}
