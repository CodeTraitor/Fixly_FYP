import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/report_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'states.dart';

/// Photo report flow: capture placeholder -> AI review -> sent.
/// [fromGallery] only changes the heading; both paths share the flow.
///
/// When [reportService] and [profile] are injected (the real app),
/// sending creates a real Firestore report; without them the flow is
/// the mock interface and never touches Firebase.
class PhotoCaptureScreen extends StatelessWidget {
  const PhotoCaptureScreen({
    super.key,
    this.fromGallery = false,
    this.reportService,
    this.profile,
  });

  final bool fromGallery;
  final ReportService? reportService;
  final AuthUserProfile? profile;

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
/// Also the manual report form ([manual] = true, reached from
/// "Report manually instead"), which submits with source `manual`
/// instead of `photo`.
class PhotoAiReviewScreen extends StatefulWidget {
  const PhotoAiReviewScreen({
    super.key,
    this.reportService,
    this.profile,
    this.manual = false,
  });

  final ReportService? reportService;
  final AuthUserProfile? profile;
  final bool manual;

  @override
  State<PhotoAiReviewScreen> createState() => _PhotoAiReviewScreenState();
}

class _PhotoAiReviewScreenState extends State<PhotoAiReviewScreen> {
  String _category = 'Pothole';
  final _localityController = TextEditingController(text: 'Model Town, Lahore');
  final _descriptionController = TextEditingController();
  bool _busy = false;
  String? _error;

  bool get _live => widget.reportService != null && widget.profile != null;

  @override
  void dispose() {
    _localityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_live) {
      // Mock interface flow (screenshots/tests): no backend call.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => PhotoSentScreen(category: _category),
        ),
      );
      return;
    }
    final locality = _localityController.text.trim();
    if (locality.isEmpty) {
      setState(() => _error = 'Enter the locality so the department '
          'can find this issue.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final profile = widget.profile!;
      final id = await widget.reportService!.createReport(
        citizenId: profile.uid,
        citizenName: profile.name,
        category: _category,
        locality: locality,
        description: _descriptionController.text,
        source: widget.manual ? 'manual' : 'photo',
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => PhotoSentScreen(
            category: _category,
            reportId: id,
            department: departmentForCategory(_category),
          ),
        ),
      );
    } on ReportException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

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
            if (widget.manual)
              const InfoBanner(
                title: 'Report manually',
                body: 'Pick the category that best matches this issue.',
                icon: Icons.edit_note_outlined,
              )
            else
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
                for (final category in reportCategories)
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
            TextField(
              controller: _localityController,
              decoration: const InputDecoration(
                labelText: 'Locality',
                hintText: 'e.g. Model Town, Lahore',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Anything the department should know?',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              InfoBanner(
                title: 'Could not send report',
                body: _error!,
                icon: Icons.error_outline,
                warning: true,
              ),
            ],
            const SizedBox(height: 28),
            if (!widget.manual) ...[
              TextButton(
                onPressed: _busy
                    ? null
                    : () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => PhotoNoDetectionScreen(
                              reportService: widget.reportService,
                              profile: widget.profile,
                            ),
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
            ],
            PrimaryButton(
              label: _busy ? 'Sending…' : 'Send report',
              icon: Icons.send_outlined,
              loading: _busy,
              onPressed: _busy ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}

class PhotoSentScreen extends StatelessWidget {
  const PhotoSentScreen({
    super.key,
    required this.category,
    this.reportId,
    this.department,
  });

  final String category;

  /// Real Firestore document id; shown in short form. Null in the
  /// mock flow.
  final String? reportId;
  final String? department;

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
                subtitle: reportId == null
                    ? 'Your $category report was assigned to the '
                        'responsible department. Follow its progress in '
                        'My Reports.'
                    : 'Your $category report #${shortReportId(reportId!)} '
                        'was routed to ${department ?? 'the responsible department'}. '
                        'Follow its progress in My Reports.',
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
