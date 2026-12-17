import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';
import 'dashcam.dart';
import 'photo_report.dart';
import 'report_details.dart';

/// Citizen shell with Home / Reports / Account bottom navigation.
class CitizenShell extends StatefulWidget {
  const CitizenShell({super.key});

  @override
  State<CitizenShell> createState() => _CitizenShellState();
}

class _CitizenShellState extends State<CitizenShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          CitizenHomeScreen(),
          MyReportsScreen(),
          CitizenAccountScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}

class CitizenHomeScreen extends StatelessWidget {
  const CitizenHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const FixlyLogo(),
          const SizedBox(height: 28),
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: FixlyColors.ink,
                height: 1.08,
              ),
              children: [
                TextSpan(text: 'Make your city\n'),
                TextSpan(
                  text: 'better',
                  style: TextStyle(color: FixlyColors.green),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Help your city find potholes as you drive.',
            style: TextStyle(fontSize: 16, color: FixlyColors.sub),
          ),
          const SizedBox(height: 26),
          Container(
            decoration: BoxDecoration(
              color: FixlyColors.dark,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RoadPlaceholder(height: 170, borderRadius: 26),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dashcam',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Automatically detect and save potholes with GPS.',
                        style: TextStyle(color: Color(0xFFD1E2D6)),
                      ),
                      const SizedBox(height: 20),
                      PrimaryButton(
                        label: 'Start dashcam',
                        icon: Icons.add_road,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const DashcamReadyScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Report with a photo',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: FixlyColors.ink,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _PhotoOption(
                  icon: Icons.camera_alt_outlined,
                  label: 'Use camera',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PhotoCaptureScreen(),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _PhotoOption(
                  icon: Icons.photo_outlined,
                  label: 'Upload photo',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const PhotoCaptureScreen(fromGallery: true),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoOption extends StatelessWidget {
  const _PhotoOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: FixlyColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: FixlyColors.green, size: 28),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: FixlyColors.ink,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: FixlyColors.sub),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  String _tab = 'All';

  List<Report> get _visible {
    if (_tab == 'All') return mockReports;
    return mockReports.where((r) => r.status.tab == _tab).toList();
  }

  @override
  Widget build(BuildContext context) {
    final reports = _visible;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SectionHeader(
            title: 'My Reports',
            subtitle: 'Track reports from dashcam and photos.',
          ),
          const SizedBox(height: 22),
          FixlyTabs(
            labels: const ['All', 'Queued', 'Synced', 'Blocked'],
            selected: _tab,
            onChanged: (tab) => setState(() => _tab = tab),
          ),
          const SizedBox(height: 18),
          const InfoBanner(
            title: '1 report waiting to sync',
            body: 'Fixly sends queued reports when you reconnect.',
          ),
          const SizedBox(height: 18),
          if (reports.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Text(
                'No reports here yet.',
                textAlign: TextAlign.center,
                style: TextStyle(color: FixlyColors.sub),
              ),
            )
          else
            for (final report in reports) ...[
              ReportCard(
                report: report,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReportDetailsScreen(report: report),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class CitizenAccountScreen extends StatelessWidget {
  const CitizenAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const FixlyLogo(),
          const SizedBox(height: 28),
          const SectionHeader(
            title: 'Account',
            subtitle: 'Mahad Akbar · Citizen',
          ),
          const SizedBox(height: 24),
          const DetailRow(
            icon: Icons.mail_outline,
            title: 'Email',
            subtitle: 'mahad@example.com',
          ),
          const SizedBox(height: 12),
          const DetailRow(
            icon: Icons.location_on_outlined,
            title: 'Home locality',
            subtitle: 'Model Town, Lahore',
          ),
          const SizedBox(height: 12),
          const DetailRow(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Repair updates and verification requests',
          ),
          const SizedBox(height: 28),
          SecondaryButton(
            label: 'Sign out',
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
