import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_flutter/core/auth/use_cases/confirm_password_reset_use_case.dart';
import 'package:productive_flutter/core/errors/app_error.dart';
import '../../helpers/mocks.dart';

void main() {
  group('ConfirmPasswordResetUseCase', () {
    late MockAuthService mockAuthService;
    late ConfirmPasswordResetUseCase useCase;

    setUp(() {
      mockAuthService = MockAuthService();
      useCase = ConfirmPasswordResetUseCase(mockAuthService);
    });

    test('should confirm reset for valid oobCode and password', () async {
      // Arrange
      when(() => mockAuthService.confirmPasswordReset(
            oobCode: any(named: 'oobCode'),
            newPassword: any(named: 'newPassword'),
          )).thenAnswer((_) async => const Right(null));

      // Act
      final result = await useCase.execute(
        oobCode: 'valid-code',
        newPassword: 'newpass123',
      );

      // Assert
      expect(result.isRight(), true);
      verify(() => mockAuthService.confirmPasswordReset(
            oobCode: 'valid-code',
            newPassword: 'newpass123',
          )).called(1);
    });

    test('should trim oobCode before passing to service', () async {
      // Arrange
      when(() => mockAuthService.confirmPasswordReset(
            oobCode: any(named: 'oobCode'),
            newPassword: any(named: 'newPassword'),
          )).thenAnswer((_) async => const Right(null));

      // Act
      await useCase.execute(oobCode: '  valid-code  ', newPassword: 'newpass123');

      // Assert
      verify(() => mockAuthService.confirmPasswordReset(
            oobCode: 'valid-code',
            newPassword: 'newpass123',
          )).called(1);
    });

    test('should return ValidationError when oobCode is empty', () async {
      // Act
      final result = await useCase.execute(oobCode: '', newPassword: 'newpass123');

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (error) {
          expect(error, isA<ValidationError>());
          expect(error.message, 'Reset code is required');
        },
        (_) => fail('Expected error but got success'),
      );
      verifyNever(() => mockAuthService.confirmPasswordReset(
            oobCode: any(named: 'oobCode'),
            newPassword: any(named: 'newPassword'),
          ));
    });

    test('should return ValidationError when password is empty', () async {
      // Act
      final result = await useCase.execute(oobCode: 'valid-code', newPassword: '');

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (error) {
          expect(error, isA<ValidationError>());
          expect(error.message, 'Password is required');
        },
        (_) => fail('Expected error but got success'),
      );
    });

    test('should return ValidationError when password < 6 chars', () async {
      // Act
      final result = await useCase.execute(oobCode: 'valid-code', newPassword: '123');

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (error) {
          expect(error, isA<ValidationError>());
          expect(error.message, 'Password must be at least 6 characters');
        },
        (_) => fail('Expected error but got success'),
      );
    });

    test('should return AuthError for an expired oobCode', () async {
      // Arrange
      const error = AuthError(
        'This reset link has expired. Please request a new one.',
      );
      when(() => mockAuthService.confirmPasswordReset(
            oobCode: any(named: 'oobCode'),
            newPassword: any(named: 'newPassword'),
          )).thenAnswer((_) async => const Left(error));

      // Act
      final result = await useCase.execute(
        oobCode: 'expired-code',
        newPassword: 'newpass123',
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (returnedError) => expect(returnedError, isA<AuthError>()),
        (_) => fail('Expected error but got success'),
      );
    });

    test('should return AuthError for a weak password (Firebase)', () async {
      // Arrange
      const error = AuthError(
        'Password is too weak. Please choose a stronger password.',
      );
      when(() => mockAuthService.confirmPasswordReset(
            oobCode: any(named: 'oobCode'),
            newPassword: any(named: 'newPassword'),
          )).thenAnswer((_) async => const Left(error));

      // Act
      final result = await useCase.execute(
        oobCode: 'valid-code',
        newPassword: 'password',
      );

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (returnedError) {
          expect(returnedError, isA<AuthError>());
          expect(returnedError.message,
              'Password is too weak. Please choose a stronger password.');
        },
        (_) => fail('Expected error but got success'),
      );
    });
  });
}
