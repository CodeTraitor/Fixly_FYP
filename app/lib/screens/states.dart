import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'dashcam.dart';
import 'photo_report.dart';

/// Which flow asked for camera access, so allowing it continues correctly.
enum PermissionFlow { dashcam, photoCamera, photoGallery }

/// Mock Android camera permission prompt (wireframe 07).
///
/// Interface only: no real permission is requested yet. Allowing continues
/// the flow that asked; denying goes to [PermissionRecoveryScreen].
class CameraPermissionScreen extends StatelessWidget {
  const CameraPermissionScreen({
    super.key,
    this.flow = PermissionFlow.dashcam,
    this.reportService,
    this.profile,
  });

  final PermissionFlow flow;

  /// Passed through to the photo report flow so it can submit a real
  /// report. The dashcam flow stays mock for now and ignores these.
  final ReportService? reportService;
  final AuthUserProfile? profile;

  void _allowed(BuildContext context) {
    final next = switch (flow) {
      PermissionFlow.dashcam => const LocationPermissionScreen(),
      PermissionFlow.photoCamera => PhotoCaptureScreen(
          reportService: reportService,
          profile: profile,
        ),
      PermissionFlow.photoGallery => PhotoCaptureScreen(
          fromGallery: true,
          reportService: reportService,
          profile: profile,
        ),
    };
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _PermissionPrompt(
      icon: Icons.camera_alt_outlined,
      question: 'Allow Fixly to take pictures and record video?',
      onAllow: () => _allowed(context),
    );
  }
}

/// Mock Android location permission prompt (wireframe 08).
class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  State<LocationPermissionScreen> createState() =>
      _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  bool _precise = true;

  void _allowed() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const DashcamReadyScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _PermissionPrompt(
      icon: Icons.location_on_outlined,
      question: "Allow Fixly to access this device's location?",
      onAllow: _allowed,
      extra: Row(
        children: [
          Expanded(
            child: ChoiceChip(
              label: const Text('Precise'),
              selected: _precise,
              onSelected: (_) => setState(() => _precise = true),
              selectedColor: FixlyColors.mint,
              labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: _precise ? FixlyColors.green : FixlyColors.sub,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ChoiceChip(
              label: const Text('Approximate'),
              selected: !_precise,
              onSelected: (_) => setState(() => _precise = false),
              selectedColor: FixlyColors.mint,
              labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: !_precise ? FixlyColors.green : FixlyColors.sub,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dimmed home backdrop with a system-style permission dialog card.
class _PermissionPrompt extends StatelessWidget {
  const _PermissionPrompt({
    required this.icon,
    required this.question,
    required this.onAllow,
    this.extra,
  });

  final IconData icon;
  final String question;
  final VoidCallback onAllow;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Dimmed citizen-home backdrop, as in the wireframes.
          Positioned.fill(
            child: Container(
              color: FixlyColors.paper,
              padding: const EdgeInsets.all(24),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 48),
                  FixlyLogo(),
                  SizedBox(height: 28),
                  Text(
                    'Make your city\nbetter',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: FixlyColors.ink,
                      height: 1.08,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            child: Container(color: FixlyColors.dark.withValues(alpha: 0.45)),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: FixlyColors.paper,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: FixlyColors.green, size: 28),
                    const SizedBox(height: 16),
                    Text(
                      question,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: FixlyColors.ink,
                        height: 1.25,
                      ),
                    ),
                    if (extra != null) ...[
                      const SizedBox(height: 18),
                      extra!,
                    ],
                    const SizedBox(height: 12),
                    _PermissionOption(
                      label: 'While using the app',
                      onTap: onAllow,
                    ),
                    _PermissionOption(label: 'Only this time', onTap: onAllow),
                    _PermissionOption(
                      label: "Don't allow",
                      emphasized: false,
                      onTap: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => const PermissionRecoveryScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionOption extends StatelessWidget {
  const _PermissionOption({
    required this.label,
    required this.onTap,
    this.emphasized = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onTap,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: emphasized ? FixlyColors.green : FixlyColors.ink,
          ),
        ),
      ),
    );
  }
}

/// Permission denied recovery (wireframe 09): guidance to Android settings.
class PermissionRecoveryScreen extends StatelessWidget {
  const PermissionRecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashcam setup')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SectionHeader(
              title: 'Access needed',
              subtitle: 'Enable camera and location to capture potholes '
                  'with an approximate GPS position.',
            ),
            const SizedBox(height: 24),
            const DetailRow(
              icon: Icons.camera_alt_outlined,
              title: 'Camera',
              subtitle: 'Access denied',
            ),
            const SizedBox(height: 12),
            const DetailRow(
              icon: Icons.location_on_outlined,
              title: 'Location',
              subtitle: 'Access denied',
            ),
            const SizedBox(height: 28),
            _GreenButton(
              label: 'Open Android settings',
              icon: Icons.settings_outlined,
              onPressed: () {
                // Interface only: real settings deep-link comes with the
                // permission plugin. Show the steps the user would follow.
                showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Enable access'),
                    content: const Text(
                      'In Android Settings, open Apps > Fixly > '
                      'Permissions, then allow Camera and Location. '
                      'Come back here and start the dashcam again.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Got it'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Back to home',
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dashcam setup state: camera ready, still waiting for a GPS fix (11).
class DashcamWaitingGpsScreen extends StatelessWidget {
  const DashcamWaitingGpsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _DashcamSetupState(
      title: 'Waiting for GPS',
      locationSubtitle: 'Getting a GPS fix',
      banner: const InfoBanner(
        title: 'Looking for a GPS signal',
        body: 'Keep Fixly open. Start when your location is ready.',
        icon: Icons.location_searching_outlined,
      ),
      primaryLabel: 'Start detection',
      // Disabled until a GPS fix arrives, as in the wireframe.
      onPrimary: null,
      secondaryLabel: 'Simulate GPS fix',
      onSecondary: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const DashcamReadyScreen(),
          ),
        );
      },
    );
  }
}

/// Dashcam setup state: ready to drive while offline (12).
class DashcamOfflineReadyScreen extends StatelessWidget {
  const DashcamOfflineReadyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _DashcamSetupState(
      title: 'Ready to drive',
      locationSubtitle: 'Approximate location ready',
      banner: const InfoBanner(
        title: "You're offline",
        body: 'Reports will be saved here and sync automatically when '
            'the connection returns.',
        icon: Icons.cloud_off_outlined,
        warning: true,
      ),
      primaryLabel: 'Start detection',
      primaryIcon: Icons.add_road,
      onPrimary: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const DashcamLiveOfflineScreen(),
          ),
        );
      },
    );
  }
}

/// Dashcam setup state: camera could not start (16).
class DashcamErrorScreen extends StatelessWidget {
  const DashcamErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _DashcamSetupState(
      title: 'Dashcam unavailable',
      cameraSubtitle: 'Camera unavailable',
      locationSubtitle: 'Approximate location ready',
      banner: const InfoBanner(
        title: 'Camera could not start',
        body: 'Close other apps using the camera and try again.',
        icon: Icons.warning_amber_outlined,
        warning: true,
      ),
      primaryLabel: 'Try again',
      onPrimary: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const DashcamReadyScreen(),
          ),
        );
      },
    );
  }
}

/// Live dashcam while offline: queue grows, sync paused (14).
class DashcamLiveOfflineScreen extends StatelessWidget {
  const DashcamLiveOfflineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DashcamLiveScreen(offline: true);
  }
}

/// Shared setup layout for the waiting / offline / error dashcam states.
class _DashcamSetupState extends StatelessWidget {
  const _DashcamSetupState({
    required this.title,
    required this.locationSubtitle,
    required this.banner,
    required this.primaryLabel,
    required this.onPrimary,
    this.cameraSubtitle = 'Ready',
    this.primaryIcon,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String cameraSubtitle;
  final String locationSubtitle;
  final InfoBanner banner;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final IconData? primaryIcon;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashcam setup')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            SectionHeader(title: title),
            const SizedBox(height: 24),
            Stack(
              children: [
                const RoadPlaceholder(height: 220),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: FixlyColors.dark.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Camera preview',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            DetailRow(
              icon: Icons.camera_alt_outlined,
              title: 'Camera',
              subtitle: cameraSubtitle,
            ),
            const SizedBox(height: 12),
            DetailRow(
              icon: Icons.location_on_outlined,
              title: 'Location',
              subtitle: locationSubtitle,
            ),
            const SizedBox(height: 12),
            banner,
            const SizedBox(height: 28),
            _GreenButton(
              label: primaryLabel,
              icon: primaryIcon,
              onPressed: onPrimary,
            ),
            if (secondaryLabel != null) ...[
              const SizedBox(height: 12),
              SecondaryButton(label: secondaryLabel!, onPressed: onSecondary),
            ],
          ],
        ),
      ),
    );
  }
}

/// Photo analysed but no issue identified (20): retake or report manually.
class PhotoNoDetectionScreen extends StatelessWidget {
  const PhotoNoDetectionScreen({super.key, this.reportService, this.profile});

  final ReportService? reportService;
  final AuthUserProfile? profile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review photo')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SectionHeader(title: 'Try another photo'),
            const SizedBox(height: 24),
            const RoadPlaceholder(height: 240, showPothole: false),
            const SizedBox(height: 20),
            const InfoBanner(
              title: 'No issue identified',
              body: 'Try a clearer photo with the road damage centered.',
              icon: Icons.warning_amber_outlined,
              warning: true,
            ),
            const SizedBox(height: 28),
            _GreenButton(
              label: 'Use camera',
              icon: Icons.camera_alt_outlined,
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => PhotoCaptureScreen(
                      reportService: reportService,
                      profile: profile,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Choose another photo',
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => PhotoCaptureScreen(
                      fromGallery: true,
                      reportService: reportService,
                      profile: profile,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                // Manual path: citizen picks the category themselves;
                // submits with source `manual`.
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => PhotoAiReviewScreen(
                      reportService: reportService,
                      profile: profile,
                      manual: true,
                    ),
                  ),
                );
              },
              child: const Text(
                'Report manually instead',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: FixlyColors.green,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dark-green full-width button used by the setup/recovery wireframes.
class _GreenButton extends StatelessWidget {
  const _GreenButton({required this.label, required this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 22),
        label: Text(
          label,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: FixlyColors.green,
          foregroundColor: Colors.white,
          disabledBackgroundColor: FixlyColors.mint,
          disabledForegroundColor: FixlyColors.sub,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
