import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_flutter/core/auth/use_cases/verify_password_reset_code_use_case.dart';
import 'package:productive_flutter/core/errors/app_error.dart';
import '../../helpers/mocks.dart';

void main() {
  group('VerifyPasswordResetCodeUseCase', () {
    late MockAuthService mockAuthService;
    late VerifyPasswordResetCodeUseCase useCase;

    setUp(() {
      mockAuthService = MockAuthService();
      useCase = VerifyPasswordResetCodeUseCase(mockAuthService);
    });

    test('should return email for a valid oobCode', () async {
      // Arrange
      when(() => mockAuthService.verifyPasswordResetCode(any()))
          .thenAnswer((_) async => const Right('test@example.com'));

      // Act
      final result = await useCase.execute('valid-code');

      // Assert
      expect(result.isRight(), true);
      result.fold(
        (error) => fail('Expected success but got error: $error'),
        (email) => expect(email, 'test@example.com'),
      );
      verify(() => mockAuthService.verifyPasswordResetCode('valid-code'))
          .called(1);
    });

    test('should trim oobCode before passing to service', () async {
      // Arrange
      when(() => mockAuthService.verifyPasswordResetCode(any()))
          .thenAnswer((_) async => const Right('test@example.com'));

      // Act
      await useCase.execute('  valid-code  ');

      // Assert
      verify(() => mockAuthService.verifyPasswordResetCode('valid-code'))
          .called(1);
    });

    test('should return ValidationError when oobCode is empty', () async {
      // Act
      final result = await useCase.execute('');

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (error) {
          expect(error, isA<ValidationError>());
          expect(error.message, 'Reset code is required');
        },
        (_) => fail('Expected error but got success'),
      );
      verifyNever(() => mockAuthService.verifyPasswordResetCode(any()));
    });

    test('should return ValidationError when oobCode is whitespace', () async {
      // Act
      final result = await useCase.execute('   ');

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (error) => expect(error, isA<ValidationError>()),
        (_) => fail('Expected error but got success'),
      );
    });

    test('should return AuthError for an expired oobCode', () async {
      // Arrange
      const error = AuthError(
        'This reset link has expired. Please request a new one.',
      );
      when(() => mockAuthService.verifyPasswordResetCode(any()))
          .thenAnswer((_) async => const Left(error));

      // Act
      final result = await useCase.execute('expired-code');

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (returnedError) {
          expect(returnedError, isA<AuthError>());
          expect(returnedError.message,
              'This reset link has expired. Please request a new one.');
        },
        (_) => fail('Expected error but got success'),
      );
    });

    test('should return AuthError for an invalid oobCode', () async {
      // Arrange
      const error = AuthError('Invalid reset link. Please request a new one.');
      when(() => mockAuthService.verifyPasswordResetCode(any()))
          .thenAnswer((_) async => const Left(error));

      // Act
      final result = await useCase.execute('invalid-code');

      // Assert
      expect(result.isLeft(), true);
      result.fold(
        (returnedError) {
          expect(returnedError, isA<AuthError>());
          expect(returnedError.message,
              'Invalid reset link. Please request a new one.');
        },
        (_) => fail('Expected error but got success'),
      );
    });
  });
}
