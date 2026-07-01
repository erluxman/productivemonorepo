import 'package:flutter/material.dart';

import '../../features/auth/reset_password_screen.dart';

/// Global navigator key so deep links can drive navigation without a
/// BuildContext (e.g. when the app is opened from a cold start).
final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>();

/// App-wide handler instance, initialized in `main()`. A platform link plugin
/// can forward received URLs to `appDeepLinkHandler?.handleUrl(url)`.
DeepLinkHandler? appDeepLinkHandler;

/// Handles incoming deep links / universal links.
///
/// Firebase password reset emails contain a URL of the form
/// `...?mode=resetPassword&oobCode=xxxxx`. Custom scheme links of the form
/// `productive://reset-password?oobCode=xxxxx` are also supported.
///
/// Note: receiving links from the platform (cold/warm start) requires a
/// platform link plugin and native intent-filter / associated-domain setup.
/// This handler is the routing target for those links once received.
class DeepLinkHandler {
  final GlobalKey<NavigatorState> navigatorKey;

  DeepLinkHandler(this.navigatorKey);

  /// Parse an incoming [url] and navigate to the appropriate screen.
  /// Malformed URLs and non-matching links are ignored (no navigation).
  void handleUrl(String url) {
    final oobCode = parseResetCode(url);
    if (oobCode != null) {
      _navigateToResetPassword(oobCode);
    }
  }

  /// Returns the oobCode when [url] is a valid password-reset link, else null.
  /// Pure and side-effect free so it can be unit tested in isolation.
  String? parseResetCode(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    final mode = uri.queryParameters['mode'];
    final oobCode = uri.queryParameters['oobCode'];

    // Firebase links carry mode=resetPassword. Custom scheme links may omit
    // mode and rely on the host/path instead.
    final isResetHost = uri.host == 'reset-password' ||
        uri.path.contains('reset-password');
    final isResetMode = mode == 'resetPassword';

    if ((isResetMode || isResetHost) && oobCode != null && oobCode.isNotEmpty) {
      return oobCode;
    }
    return null;
  }

  void _navigateToResetPassword(String oobCode) {
    navigatorKey.currentState?.push(
      MaterialPageRoute(
        builder: (_) => ResetPasswordScreen(oobCode: oobCode),
      ),
    );
  }
}
