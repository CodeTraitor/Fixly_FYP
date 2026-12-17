// Mock models and data for the interface build.
//
// These mirror the wireframe mockups. No backend is wired yet: when Firebase
// lands, these classes become the shape of the Firestore documents.

enum ReportStatus { queued, assigned, inReview, syncBlocked, verified }

extension ReportStatusLabel on ReportStatus {
  String get label {
    switch (this) {
      case ReportStatus.queued:
        return 'Queued';
      case ReportStatus.assigned:
        return 'Assigned';
      case ReportStatus.inReview:
        return 'In review';
      case ReportStatus.syncBlocked:
        return 'Sync blocked';
      case ReportStatus.verified:
        return 'Verified';
    }
  }

  /// Tab buckets used on the My Reports screen.
  String get tab {
    switch (this) {
      case ReportStatus.queued:
        return 'Queued';
      case ReportStatus.syncBlocked:
        return 'Blocked';
      case ReportStatus.assigned:
      case ReportStatus.inReview:
      case ReportStatus.verified:
        return 'Synced';
    }
  }
}

class Report {
  const Report({
    required this.id,
    required this.category,
    required this.capturedLabel,
    required this.source,
    required this.status,
    required this.locationLabel,
    this.severity,
    this.department,
    this.note,
  });

  final String id;
  final String category;
  final String capturedLabel;
  final String source; // Dashcam or Photo
  final ReportStatus status;
  final String locationLabel;

  /// 0-100, null while the two AI reviews are still pending.
  final int? severity;
  final String? department;
  final String? note;

  String get title => '$category · $id';
  String get meta => '$capturedLabel · $source';
  String get severityLabel =>
      severity == null ? 'Severity pending' : 'Severity $severity/100';
}

const List<Report> mockReports = [
  Report(
    id: 'FL-1044',
    category: 'Pothole',
    capturedLabel: 'Today, 9:41 AM',
    source: 'Dashcam',
    status: ReportStatus.queued,
    locationLabel: 'Model Town, Lahore · GPS ±12 m',
    note: 'Waiting to sync. Fixly sends queued reports when you reconnect.',
  ),
  Report(
    id: 'FL-1043',
    category: 'Pothole',
    capturedLabel: 'Today, 9:38 AM',
    source: 'Dashcam',
    status: ReportStatus.assigned,
    locationLabel: 'Model Town, Lahore · GPS ±12 m',
    severity: 72,
    department: 'Roads Department',
    note: 'Severity increased from 56 after 2 reports of this pothole '
        'were merged.',
  ),
  Report(
    id: 'OBS-2179',
    category: 'Pothole',
    capturedLabel: 'Today, 9:26 AM',
    source: 'Dashcam',
    status: ReportStatus.inReview,
    locationLabel: 'Garden Town, Lahore · GPS ±15 m',
    note: 'One of two reviews complete. Fixly will show a severity score '
        'once both reviews approve the issue.',
  ),
  Report(
    id: 'FL-1038',
    category: 'Pothole',
    capturedLabel: 'Yesterday',
    source: 'Dashcam',
    status: ReportStatus.syncBlocked,
    locationLabel: 'Johar Town, Lahore · GPS ±18 m',
    note: 'Sign in again to sync. Your report is saved on this device.',
  ),
];

enum TaskStatus { assigned, inProgress, awaitingVerification, verified }

extension TaskStatusLabel on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.assigned:
        return 'Assigned';
      case TaskStatus.inProgress:
        return 'In progress';
      case TaskStatus.awaitingVerification:
        return 'Awaiting verification';
      case TaskStatus.verified:
        return 'Verified';
    }
  }

  String get tab {
    switch (this) {
      case TaskStatus.assigned:
        return 'Assigned';
      case TaskStatus.inProgress:
      case TaskStatus.awaitingVerification:
        return 'In progress';
      case TaskStatus.verified:
        return 'Completed';
    }
  }
}

class RepairTask {
  const RepairTask({
    required this.id,
    required this.title,
    required this.locationLabel,
    required this.status,
    required this.severity,
    required this.reportId,
  });

  final String id;
  final String title;
  final String locationLabel;
  final TaskStatus status;
  final int severity;
  final String reportId;
}

const List<RepairTask> mockTasks = [
  RepairTask(
    id: 'T-204',
    title: 'Repair pothole',
    locationLabel: 'Model Town, Lahore',
    status: TaskStatus.assigned,
    severity: 72,
    reportId: 'FL-1043',
  ),
  RepairTask(
    id: 'T-205',
    title: 'Repair pothole',
    locationLabel: 'Garden Town, Lahore',
    status: TaskStatus.assigned,
    severity: 65,
    reportId: 'FL-1041',
  ),
  RepairTask(
    id: 'T-198',
    title: 'Repair pothole',
    locationLabel: 'Johar Town, Lahore',
    status: TaskStatus.inProgress,
    severity: 58,
    reportId: 'FL-1031',
  ),
  RepairTask(
    id: 'T-190',
    title: 'Repair pothole',
    locationLabel: 'Model Town, Lahore',
    status: TaskStatus.verified,
    severity: 48,
    reportId: 'FL-1019',
  ),
];
