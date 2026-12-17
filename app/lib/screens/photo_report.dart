import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import 'states.dart';

/// Photo report flow: capture placeholder -> AI review -> sent.
/// [fromGallery] only changes the heading; both paths share the flow.
class PhotoCaptureScreen extends StatelessWidget {
  const PhotoCaptureScreen({super.key, this.fromGallery = false});

  final bool fromGallery;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FixlyColors.dark,
      appBar: AppBar(
        backgroundColor: FixlyColors.dark,
        foregroundColor: Colors.white,
        title: Text(fromGallery ? 'Choose a photo' : 'Report with a photo'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Stack(
              children: [
                const RoadPlaceholder(height: 420, borderRadius: 24),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: FixlyColors.dark.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: Color(0xFFA9E2BD),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Model Town, Lahore · GPS ±12 m',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Frame the issue clearly. Fixly will classify it and attach '
              'your location automatically.',
              style: TextStyle(color: Color(0xFFD1E2D6)),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: fromGallery ? 'Use this photo' : 'Capture photo',
              icon: fromGallery ? Icons.photo_outlined : Icons.camera_alt,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PhotoAiReviewScreen(),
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

/// AI review: suggested category the citizen can confirm or change.
class PhotoAiReviewScreen extends StatefulWidget {
  const PhotoAiReviewScreen({super.key});

  @override
  State<PhotoAiReviewScreen> createState() => _PhotoAiReviewScreenState();
}

class _PhotoAiReviewScreenState extends State<PhotoAiReviewScreen> {
  String _category = 'Pothole';

  static const List<String> _categories = [
    'Pothole',
    'Garbage',
    'Sewage leak',
    'Streetlight',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review report')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const RoadPlaceholder(height: 240),
            const SizedBox(height: 20),
            const InfoBanner(
              title: 'AI suggestion: Pothole',
              body: 'Confidence 87%. Change the category if this is wrong.',
              icon: Icons.auto_awesome_outlined,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final category in _categories)
                  ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                    selectedColor: FixlyColors.mint,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _category == category
                          ? FixlyColors.green
                          : FixlyColors.sub,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const DetailRow(
              icon: Icons.location_on_outlined,
              title: 'Approximate location',
              subtitle: 'Model Town, Lahore · GPS ±12 m',
            ),
            const SizedBox(height: 16),
            const TextField(
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Anything the department should know?',
              ),
            ),
            const SizedBox(height: 28),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const PhotoNoDetectionScreen(),
                  ),
                );
              },
              child: const Text(
                'AI found nothing in this photo?',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: FixlyColors.green,
                ),
              ),
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              label: 'Send report',
              icon: Icons.send_outlined,
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => PhotoSentScreen(category: _category),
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

class PhotoSentScreen extends StatelessWidget {
  const PhotoSentScreen({super.key, required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: FixlyColors.mint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 38,
                  color: FixlyColors.green,
                ),
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'Report sent',
                subtitle: 'Your $category report was assigned to the '
                    'responsible department. Follow its progress in '
                    'My Reports.',
              ),
              const Spacer(),
              PrimaryButton(
                label: 'Done',
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
