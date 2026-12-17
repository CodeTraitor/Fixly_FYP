import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth.dart';
import 'services/auth_service.dart';
import 'theme.dart';

/// Real entry point: initializes Firebase (project fixly-39b04) and
/// injects the real auth service. Tests pump [FixlyApp] or individual
/// screens directly without a service/fake, so they never initialize
/// or call Firebase.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(FixlyApp(authService: FirebaseAuthService()));
}

class FixlyApp extends StatelessWidget {
  const FixlyApp({super.key, this.authService});

  /// When set, the splash restores any persisted session and routes
  /// by role; when null (tests) the splash is static.
  final AuthService? authService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fixly',
      debugShowCheckedModeBanner: false,
      theme: buildFixlyTheme(),
      home: SplashScreen(authService: authService),
    );
  }
}
