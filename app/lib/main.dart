import 'package:flutter/material.dart';

import 'screens/auth.dart';
import 'theme.dart';

void main() {
  runApp(const FixlyApp());
}

class FixlyApp extends StatelessWidget {
  const FixlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fixly',
      debugShowCheckedModeBanner: false,
      theme: buildFixlyTheme(),
      home: const SplashScreen(),
    );
  }
}
