import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';

/// Dashcam ready state: safety note, GPS/sync status, start button.
class DashcamReadyScreen extends StatelessWidget {
  const DashcamReadyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashcam')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SectionHeader(
              title: 'Ready to drive',
              subtitle: 'Mount your phone, start the session while parked, '
                  'then drive hands-free.',
            ),
            const SizedBox(height: 24),
            const RoadPlaceholder(height: 220),
            const SizedBox(height: 20),
            const DetailRow(
              icon: Icons.location_on_outlined,
              title: 'GPS active',
              subtitle: 'Model Town, Lahore · accuracy ±12 m',
            ),
            const SizedBox(height: 12),
            const DetailRow(
              icon: Icons.cloud_done_outlined,
              title: 'Sync connected',
              subtitle: 'Reports upload automatically. Offline reports '
                  'queue on this device.',
            ),
            const SizedBox(height: 12),
            const InfoBanner(
              title: 'Hands-free while driving',
              body: 'Fixly detects potholes automatically. Do not use '
                  'controls while the vehicle is moving.',
              icon: Icons.directions_car_outlined,
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Start session',
              icon: Icons.play_arrow,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DashcamLiveScreen(),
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

/// Live dashcam: mock detection overlay, counters, GPS/sync indicators.
class DashcamLiveScreen extends StatelessWidget {
  const DashcamLiveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FixlyColors.dark,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                const Text(
                  'Dashcam',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF9E7D),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'LIVE',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              'Detecting potholes',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Hands-free session active',
              style: TextStyle(fontSize: 16, color: Color(0xFFD1E2D6)),
            ),
            const SizedBox(height: 24),
            Stack(
              children: [
                const RoadPlaceholder(height: 340, borderRadius: 24),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: FixlyColors.dark,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      '05:42',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Mock detection bounding box over the pothole.
                Positioned(
                  left: 110,
                  right: 110,
                  bottom: 62,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: FixlyColors.lime,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Pothole',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: FixlyColors.dark,
                          ),
                        ),
                      ),
                      Container(
                        height: 54,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: FixlyColors.lime,
                            width: 3,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Row(
              children: [
                Expanded(child: _CounterCard(value: '2', label: 'Detections')),
                SizedBox(width: 14),
                Expanded(child: _CounterCard(value: '0', label: 'In queue')),
              ],
            ),
            const SizedBox(height: 20),
            const Row(
              children: [
                Icon(Icons.location_on_outlined, color: Color(0xFFA9E2BD)),
                SizedBox(width: 8),
                Text(
                  'GPS active',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFA9E2BD),
                  ),
                ),
                SizedBox(width: 28),
                Icon(Icons.cloud_outlined, color: Color(0xFFA9E2BD)),
                SizedBox(width: 8),
                Text(
                  'Sync connected',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFA9E2BD),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 36),
            PrimaryButton(
              label: 'End session',
              icon: Icons.stop,
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => const DashcamSummaryScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'Use controls only while parked.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFD1E2D6)),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterCard extends StatelessWidget {
  const _CounterCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: FixlyColors.cardDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w800,
              color: FixlyColors.lime,
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
}

/// Session summary after ending a dashcam drive.
class DashcamSummaryScreen extends StatelessWidget {
  const DashcamSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Session summary')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SectionHeader(
              title: 'Drive complete',
              subtitle: 'Your detections were saved with GPS evidence.',
            ),
            const SizedBox(height: 24),
            const DetailRow(
              icon: Icons.timer_outlined,
              title: 'Session time',
              subtitle: '5 minutes 42 seconds',
            ),
            const SizedBox(height: 12),
            const DetailRow(
              icon: Icons.search,
              title: 'Potholes detected',
              subtitle: '2 detections · 1 merged with an existing report',
            ),
            const SizedBox(height: 12),
            const DetailRow(
              icon: Icons.cloud_done_outlined,
              title: 'Sync status',
              subtitle: '1 report queued · uploads when you reconnect',
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: 'Done',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
