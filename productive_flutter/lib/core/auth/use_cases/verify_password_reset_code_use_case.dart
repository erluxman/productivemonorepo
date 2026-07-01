import 'package:fpdart/fpdart.dart';

import '../../errors/app_error.dart';
import '../services/auth_service.dart';

/// Use case for verifying a password reset code (oobCode) from an email link
/// Following cursor rules: Use cases return Either<AppError, T>
class VerifyPasswordResetCodeUseCase {
  final AuthService _authService;

  VerifyPasswordResetCodeUseCase(this._authService);

  Future<Either<AppError, String>> execute(String oobCode) async {
    // Validation
    if (oobCode.trim().isEmpty) {
      return const Left(ValidationError('Reset code is required'));
    }

    // Delegate to service
    return _authService.verifyPasswordResetCode(oobCode.trim());
  }
}
