// Report / task models shared by the mock interface states and the
// real Firestore reports flow (`lib/services/report_service.dart` maps
// `reports/{id}` documents onto [Report]).
//
// [ReportStatus.submitted], [ReportStatus.inProgress],
// [ReportStatus.awaitingVerification] and [ReportStatus.reopened] are
// the live lifecycle states stored in Firestore; `queued`, `inReview`
// and `syncBlocked` remain for the still-mock dashcam/offline states.

enum ReportStatus {
  queued,
  submitted,
  assigned,
  inProgress,
  awaitingVerification,
  verified,
  reopened,
  inReview,
  syncBlocked,
}

extension ReportStatusLabel on ReportStatus {
  String get label {
    switch (this) {
      case ReportStatus.queued:
        return 'Queued';
      case ReportStatus.submitted:
        return 'Submitted';
      case ReportStatus.assigned:
        return 'Assigned';
      case ReportStatus.inProgress:
        return 'In progress';
      case ReportStatus.awaitingVerification:
        return 'Awaiting verification';
      case ReportStatus.verified:
        return 'Verified';
      case ReportStatus.reopened:
        return 'Reopened';
      case ReportStatus.inReview:
        return 'In review';
      case ReportStatus.syncBlocked:
        return 'Sync blocked';
    }
  }

  /// Value written to Firestore `reports/{id}.status`, or null for the
  /// mock-only states that never reach the backend.
  String? get firestoreValue {
    switch (this) {
      case ReportStatus.submitted:
        return 'submitted';
      case ReportStatus.assigned:
        return 'assigned';
      case ReportStatus.inProgress:
        return 'in_progress';
      case ReportStatus.awaitingVerification:
        return 'awaiting_verification';
      case ReportStatus.verified:
        return 'verified';
      case ReportStatus.reopened:
        return 'reopened';
      case ReportStatus.queued:
      case ReportStatus.inReview:
      case ReportStatus.syncBlocked:
        return null;
    }
  }

  /// Tab buckets used on the My Reports screen
  /// (All / Active / Awaiting / Verified).
  String get tab {
    switch (this) {
      case ReportStatus.awaitingVerification:
        return 'Awaiting';
      case ReportStatus.verified:
        return 'Verified';
      case ReportStatus.queued:
      case ReportStatus.submitted:
      case ReportStatus.assigned:
      case ReportStatus.inProgress:
      case ReportStatus.reopened:
      case ReportStatus.inReview:
      case ReportStatus.syncBlocked:
        return 'Active';
    }
  }

  /// Tab buckets used on the employee Assigned tasks screen
  /// (Assigned / In progress / Completed).
  String get taskTab {
    switch (this) {
      case ReportStatus.inProgress:
      case ReportStatus.awaitingVerification:
        return 'In progress';
      case ReportStatus.verified:
        return 'Completed';
      case ReportStatus.queued:
      case ReportStatus.submitted:
      case ReportStatus.assigned:
      case ReportStatus.reopened:
      case ReportStatus.inReview:
      case ReportStatus.syncBlocked:
        return 'Assigned';
    }
  }
}

/// One entry of a report's Firestore `history` array.
class ReportHistoryEntry {
  const ReportHistoryEntry({
    required this.status,
    this.at,
    this.by,
    this.note,
  });

  final ReportStatus status;
  final DateTime? at;

  /// Display name of whoever made the change (citizen or employee).
  final String? by;
  final String? note;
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
    this.description,
    this.citizenId,
    this.citizenName,
    this.assignedEmployeeId,
    this.assignedEmployeeName,
    this.createdAt,
    this.updatedAt,
    this.history = const [],
  });

  /// Firestore document id for real reports, wireframe id for mocks.
  final String id;
  final String category;
  final String capturedLabel;
  final String source; // Photo, Manual or Dashcam (display label)
  final ReportStatus status;

  /// Locality for real reports; locality + GPS note for mocks.
  final String locationLabel;

  /// 0-100, null while severity has not been scored yet.
  final int? severity;
  final String? department;
  final String? note;

  /// Citizen-written description (real reports only).
  final String? description;
  final String? citizenId;
  final String? citizenName;
  final String? assignedEmployeeId;
  final String? assignedEmployeeName;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<ReportHistoryEntry> history;

  /// Short human-facing form of [id]: mock ids are already short,
  /// Firestore ids are shown as their first six characters, uppercased.
  String get shortId => id.length <= 8 ? id : id.substring(0, 6).toUpperCase();

  String get title => '$category · $shortId';
  String get meta => '$capturedLabel · $source';
  String get severityLabel =>
      severity == null ? 'Severity pending' : 'Severity $severity/100';

  Report copyWith({
    ReportStatus? status,
    List<ReportHistoryEntry>? history,
  }) {
    return Report(
      id: id,
      category: category,
      capturedLabel: capturedLabel,
      source: source,
      status: status ?? this.status,
      locationLabel: locationLabel,
      severity: severity,
      department: department,
      note: note,
      description: description,
      citizenId: citizenId,
      citizenName: citizenName,
      assignedEmployeeId: assignedEmployeeId,
      assignedEmployeeName: assignedEmployeeName,
      createdAt: createdAt,
      updatedAt: updatedAt,
      history: history ?? this.history,
    );
  }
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
