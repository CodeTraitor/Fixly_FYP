import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import 'citizen.dart';
import 'employee.dart';

enum UserRole { citizen, employee }

/// Splash: dark green, logo, tagline, then sign-in.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FixlyColors.dark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const FixlyLogo(size: 64, showWordmark: false),
              const SizedBox(height: 20),
              const Text(
                'Fixly',
                style: TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'AI-powered civic issue detection, deduplication, and '
                'routing for Punjab.',
                style: TextStyle(fontSize: 17, color: Color(0xFFD1E2D6)),
              ),
              const SizedBox(height: 32),
              const RoadPlaceholder(height: 200),
              const Spacer(),
              PrimaryButton(
                label: 'Get started',
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const SignInScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  UserRole _role = UserRole.citizen;

  void _signIn() {
    final Widget home = _role == UserRole.citizen
        ? const CitizenShell()
        : const EmployeeShell();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => home),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const FixlyLogo(),
            const SizedBox(height: 36),
            const SectionHeader(
              title: 'Welcome back',
              subtitle: 'Sign in to report and track civic issues.',
            ),
            const SizedBox(height: 24),
            FixlyTabs(
              labels: const ['Citizen', 'Employee'],
              selected: _role == UserRole.citizen ? 'Citizen' : 'Employee',
              onChanged: (label) {
                setState(() {
                  _role =
                      label == 'Citizen' ? UserRole.citizen : UserRole.employee;
                });
              },
            ),
            const SizedBox(height: 24),
            TextField(
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: _role == UserRole.citizen
                    ? 'Email'
                    : 'Employee ID or email',
                prefixIcon: const Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 16),
            const TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline),
                suffixIcon: Icon(Icons.visibility_outlined),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ResetPasswordScreen(),
                    ),
                  );
                },
                child: const Text('Forgot password?'),
              ),
            ),
            const SizedBox(height: 8),
            PrimaryButton(label: 'Sign in', onPressed: _signIn),
            const SizedBox(height: 16),
            if (_role == UserRole.citizen)
              SecondaryButton(
                label: 'Create account',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SignUpScreen(),
                    ),
                  );
                },
              )
            else
              const InfoBanner(
                title: 'Employee accounts are created by your administrator',
                body: 'Employee accounts are created by your department '
                    'administrator. Contact your department office if you '
                    "don't have login details.",
                icon: Icons.admin_panel_settings_outlined,
              ),
          ],
        ),
      ),
    );
  }
}

/// Citizen-only sign-up. Employee accounts are created by the department
/// administrator, so there is no employee sign-up path in the app.
class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SectionHeader(
              title: 'Citizen sign-up',
              subtitle: 'Report potholes and track repairs in your city.',
            ),
            const SizedBox(height: 28),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            const TextField(
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 16),
            const TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Create account',
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(
                    builder: (_) => const CitizenShell(),
                  ),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SectionHeader(
              title: 'Forgot your password?',
              subtitle: 'Enter your email and we will send a reset link.',
            ),
            const SizedBox(height: 28),
            const TextField(
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: 24),
            if (_sent) ...[
              const InfoBanner(
                title: 'Reset link sent',
                body: 'Check your inbox and follow the link to choose a '
                    'new password.',
                icon: Icons.mark_email_read_outlined,
              ),
              const SizedBox(height: 24),
            ],
            PrimaryButton(
              label: _sent ? 'Send again' : 'Send reset link',
              onPressed: () => setState(() => _sent = true),
            ),
          ],
        ),
      ),
    );
  }
}
