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
            SecondaryButton(
              label: 'Create account',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SignUpScreen(role: _role),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final isCitizen = role == UserRole.citizen;
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            SectionHeader(
              title: isCitizen ? 'Citizen sign-up' : 'Employee sign-up',
              subtitle: isCitizen
                  ? 'Report potholes and track repairs in your city.'
                  : 'Use the employee ID issued by your department officer.',
            ),
            const SizedBox(height: 28),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: isCitizen ? 'Email' : 'Employee ID',
                prefixIcon: Icon(
                  isCitizen ? Icons.mail_outline : Icons.badge_outlined,
                ),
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
            if (!isCitizen) ...[
              const SizedBox(height: 16),
              const InfoBanner(
                title: 'Department verification',
                body: 'Your department officer must approve this account '
                    'before tasks are assigned to you.',
                icon: Icons.verified_user_outlined,
              ),
            ],
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Create account',
              onPressed: () {
                final Widget home =
                    isCitizen ? const CitizenShell() : const EmployeeShell();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(builder: (_) => home),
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
