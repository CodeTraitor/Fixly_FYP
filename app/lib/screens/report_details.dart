import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

/// Report details. Covers the assigned/severity state and, when the report
/// is still in AI review, the in-review state from the wireframes.
class ReportDetailsScreen extends StatelessWidget {
  const ReportDetailsScreen({super.key, required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    final inReview = report.status == ReportStatus.inReview;
    return Scaffold(
      appBar: AppBar(title: const Text('Report details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    report.category,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
                Text(
                  report.id,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: FixlyColors.sub,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusPill.forReport(report.status),
            ),
            const SizedBox(height: 20),
            const RoadPlaceholder(height: 220),
            const SizedBox(height: 20),
            DetailRow(
              icon: Icons.location_on_outlined,
              title: 'Approximate location',
              subtitle: report.locationLabel,
            ),
            const SizedBox(height: 12),
            DetailRow(
              icon: Icons.schedule_outlined,
              title: 'Captured',
              subtitle: '${report.capturedLabel} · ${report.source}',
            ),
            const SizedBox(height: 20),
            if (report.severity != null)
              InfoBanner(
                title: 'Severity score · ${report.severity}/100',
                body: report.note ?? '',
                icon: Icons.bolt_outlined,
              )
            else
              InfoBanner(
                title: inReview
                    ? 'One of two reviews complete'
                    : report.status.label,
                body: report.note ?? 'Severity pending.',
                icon: inReview
                    ? Icons.schedule_outlined
                    : Icons.cloud_outlined,
              ),
            if (report.department != null) ...[
              const SizedBox(height: 12),
              DetailRow(
                icon: Icons.check_circle_outline,
                title: report.department!,
                subtitle: 'Automatically assigned · 9:39 AM',
              ),
            ],
            const SizedBox(height: 28),
            if (report.status == ReportStatus.syncBlocked)
              PrimaryButton(
                label: 'Sign in again to sync',
                onPressed: () => Navigator.of(context).pop(),
              ),
          ],
        ),
      ),
    );
  }
}
