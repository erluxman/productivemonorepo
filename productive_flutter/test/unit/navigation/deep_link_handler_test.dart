import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productive_flutter/core/navigation/deep_link_handler.dart';

void main() {
  group('DeepLinkHandler', () {
    late DeepLinkHandler handler;

    setUp(() {
      handler = DeepLinkHandler(GlobalKey<NavigatorState>());
    });

    test('extracts oobCode from a Firebase reset URL', () {
      const url =
          'https://productive-78c0e.firebaseapp.com/__/auth/action?mode=resetPassword&oobCode=ABC123&lang=en';

      expect(handler.parseResetCode(url), 'ABC123');
    });

    test('extracts oobCode from a custom scheme reset URL', () {
      const url = 'productive://reset-password?oobCode=XYZ789';

      expect(handler.parseResetCode(url), 'XYZ789');
    });

    test('returns null when oobCode is missing', () {
      const url =
          'https://productive-78c0e.firebaseapp.com/__/auth/action?mode=resetPassword';

      expect(handler.parseResetCode(url), isNull);
    });

    test('returns null for a different mode', () {
      const url =
          'https://productive-78c0e.firebaseapp.com/__/auth/action?mode=verifyEmail&oobCode=ABC123';

      expect(handler.parseResetCode(url), isNull);
    });

    test('returns null for a malformed URL without crashing', () {
      expect(handler.parseResetCode('::::not a url::::'), isNull);
    });
  });
}
