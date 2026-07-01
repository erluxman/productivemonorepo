import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:productive_flutter/core/auth/providers/auth_provider.dart';
import 'package:productive_flutter/core/errors/app_error.dart';
import 'package:productive_flutter/features/auth/reset_password_screen.dart';
import '../../helpers/mocks.dart';

void main() {
  group('ResetPasswordScreen', () {
    late MockAuthService mockAuthService;

    setUp(() {
      mockAuthService = MockAuthService();
    });

    Widget buildScreen() {
      return ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(mockAuthService),
        ],
        child: const MaterialApp(
          home: ResetPasswordScreen(oobCode: 'test-code'),
        ),
      );
    }

    ElevatedButton submitButton(WidgetTester tester) {
      return tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Update Password'),
      );
    }

    testWidgets('verify success shows email and enables form', (tester) async {
      // Arrange
      when(() => mockAuthService.verifyPasswordResetCode(any()))
          .thenAnswer((_) async => const Right('user@example.com'));

      // Act
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('user@example.com'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'New Password'), findsOneWidget);
      expect(
        find.widgetWithText(TextFormField, 'Confirm Password'),
        findsOneWidget,
      );
    });

    testWidgets('verify failure shows error and request-new button',
        (tester) async {
      // Arrange
      when(() => mockAuthService.verifyPasswordResetCode(any())).thenAnswer(
        (_) async => const Left(
          AuthError('This reset link has expired. Please request a new one.'),
        ),
      );

      // Act
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      // Assert
      expect(
        find.text('This reset link has expired. Please request a new one.'),
        findsOneWidget,
      );
      expect(find.text('Request New Reset Email'), findsOneWidget);
    });

    testWidgets('submit disabled when passwords mismatch', (tester) async {
      // Arrange
      when(() => mockAuthService.verifyPasswordResetCode(any()))
          .thenAnswer((_) async => const Right('user@example.com'));

      // Act
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'abcdef');
      await tester.enterText(find.byType(TextFormField).at(1), 'abcdeZ');
      await tester.pump();

      // Assert
      expect(submitButton(tester).onPressed, isNull);
    });

    testWidgets('submit disabled when password too weak', (tester) async {
      // Arrange
      when(() => mockAuthService.verifyPasswordResetCode(any()))
          .thenAnswer((_) async => const Right('user@example.com'));

      // Act
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), '123');
      await tester.enterText(find.byType(TextFormField).at(1), '123');
      await tester.pump();

      // Assert
      expect(submitButton(tester).onPressed, isNull);
    });

    testWidgets('valid submit shows success snackbar', (tester) async {
      // Arrange
      when(() => mockAuthService.verifyPasswordResetCode(any()))
          .thenAnswer((_) async => const Right('user@example.com'));
      when(() => mockAuthService.confirmPasswordReset(
            oobCode: any(named: 'oobCode'),
            newPassword: any(named: 'newPassword'),
          )).thenAnswer((_) async => const Right(null));

      // Act
      await tester.pumpWidget(buildScreen());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'newpass123');
      await tester.enterText(find.byType(TextFormField).at(1), 'newpass123');
      await tester.pump();

      expect(submitButton(tester).onPressed, isNotNull);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Update Password'));
      await tester.pump(); // run confirm async
      await tester.pump(); // process result + show snackbar

      // Assert
      expect(find.text('Password updated. Please log in.'), findsOneWidget);
      verify(() => mockAuthService.confirmPasswordReset(
            oobCode: 'test-code',
            newPassword: 'newpass123',
          )).called(1);
    });
  });
}
