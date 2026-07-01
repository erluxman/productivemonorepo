import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:productive_flutter/features/app.dart';
import 'package:productive_flutter/core/navigation/deep_link_handler.dart';

void main() async {
  // Enable Flutter scrolling on desktop platforms
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Set scroll behavior for desktop platforms
  GestureBinding.instance.resamplingEnabled = true;

  // Deep link handler for password-reset (and future) links. Actual link
  // reception requires a platform link plugin + native configuration; this
  // handler is the routing target once a link is received.
  appDeepLinkHandler = DeepLinkHandler(rootNavigatorKey);

  runApp(
    const ProviderScope(
      child: ProductiveApp(),
    ),
  );
}
