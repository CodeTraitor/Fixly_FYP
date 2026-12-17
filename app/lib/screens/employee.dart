import 'package:flutter/material.dart';

import '../models.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

/// Employee shell with Tasks / Account bottom navigation.
class EmployeeShell extends StatefulWidget {
  const EmployeeShell({super.key, this.authService, this.profile});

  final AuthService? authService;
  final AuthUserProfile? profile;

  @override
  State<EmployeeShell> createState() => _EmployeeShellState();
}

class _EmployeeShellState extends State<EmployeeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const EmployeeTasksScreen(),
          EmployeeAccountScreen(
            authService: widget.authService,
            profile: widget.profile,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Tasks',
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

class EmployeeTasksScreen extends StatefulWidget {
  const EmployeeTasksScreen({super.key});

  @override
  State<EmployeeTasksScreen> createState() => _EmployeeTasksScreenState();
}

class _EmployeeTasksScreenState extends State<EmployeeTasksScreen> {
  String _tab = 'Assigned';

  List<RepairTask> get _visible =>
      mockTasks.where((t) => t.status.tab == _tab).toList();

  @override
  Widget build(BuildContext context) {
    final tasks = _visible;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const FixlyLogo(),
          const SizedBox(height: 28),
          const SectionHeader(
            title: 'Assigned tasks',
            subtitle: 'Roads Department',
          ),
          const SizedBox(height: 22),
          FixlyTabs(
            labels: const ['Assigned', 'In progress', 'Completed'],
            selected: _tab,
            onChanged: (tab) => setState(() => _tab = tab),
          ),
          const SizedBox(height: 18),
          if (tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Text(
                'No tasks here yet.',
                textAlign: TextAlign.center,
                style: TextStyle(color: FixlyColors.sub),
              ),
            )
          else
            for (final task in tasks) ...[
              _TaskCard(
                task: task,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TaskDetailsScreen(task: task),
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

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onTap});

  final RepairTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: FixlyColors.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                width: 84,
                child: RoadPlaceholder(height: 104, borderRadius: 16),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${task.title} · ${task.id}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.locationLabel,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    StatusPill.forTask(task.status),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: FixlyColors.sub),
            ],
          ),
        ),
      ),
    );
  }
}

/// Task details with start-repair and repair-proof actions.
class TaskDetailsScreen extends StatefulWidget {
  const TaskDetailsScreen({super.key, required this.task});

  final RepairTask task;

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late TaskStatus _status = widget.task.status;
  bool _proofAttached = false;

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Scaffold(
      appBar: AppBar(title: const Text('Task details')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              '${task.title} · ${task.id}',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: StatusPill.forTask(_status),
            ),
            const SizedBox(height: 20),
            const RoadPlaceholder(height: 220),
            const SizedBox(height: 20),
            DetailRow(
              icon: Icons.location_on_outlined,
              title: 'Location',
              subtitle: '${task.locationLabel} · Report ${task.reportId}',
            ),
            const SizedBox(height: 12),
            DetailRow(
              icon: Icons.bolt_outlined,
              title: 'Severity ${task.severity}/100',
              subtitle: 'Merged citizen reports raised this score.',
            ),
            const SizedBox(height: 24),
            if (_status == TaskStatus.assigned)
              PrimaryButton(
                label: 'Start repair',
                icon: Icons.construction_outlined,
                onPressed: () =>
                    setState(() => _status = TaskStatus.inProgress),
              ),
            if (_status == TaskStatus.inProgress) ...[
              const InfoBanner(
                title: 'Repair proof required',
                body: 'Attach an after-repair photo before this task can '
                    'be verified.',
                icon: Icons.photo_camera_outlined,
              ),
              const SizedBox(height: 16),
              if (_proofAttached) ...[
                const RoadPlaceholder(
                  height: 180,
                  showPothole: false,
                  borderRadius: 20,
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Submit for verification',
                  icon: Icons.verified_outlined,
                  onPressed: () => setState(
                    () => _status = TaskStatus.awaitingVerification,
                  ),
                ),
              ] else
                PrimaryButton(
                  label: 'Attach repair proof',
                  icon: Icons.add_a_photo_outlined,
                  onPressed: () => setState(() => _proofAttached = true),
                ),
            ],
            if (_status == TaskStatus.awaitingVerification)
              const InfoBanner(
                title: 'Awaiting verification',
                body: 'The department and reporting citizen will confirm '
                    'the repair before this task closes.',
                icon: Icons.schedule_outlined,
              ),
            if (_status == TaskStatus.verified)
              const InfoBanner(
                title: 'Repair verified',
                body: 'This task is complete and the citizen confirmed '
                    'the fix.',
                icon: Icons.verified_outlined,
              ),
          ],
        ),
      ),
    );
  }
}

class EmployeeAccountScreen extends StatefulWidget {
  const EmployeeAccountScreen({super.key, this.authService, this.profile});

  final AuthService? authService;
  final AuthUserProfile? profile;

  @override
  State<EmployeeAccountScreen> createState() => _EmployeeAccountScreenState();
}

class _EmployeeAccountScreenState extends State<EmployeeAccountScreen> {
  late final AuthService _auth = widget.authService ?? FirebaseAuthService();
  bool _busy = false;
  String? _error;

  Future<void> _signOut() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _auth.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => SignInScreen(authService: _auth),
        ),
        (route) => false,
      );
    } on AuthException catch (e) {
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
    final profile = widget.profile;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const FixlyLogo(),
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Account',
            subtitle: profile == null
                ? 'Field employee · Roads Department'
                : '${profile.name.isEmpty ? 'Field employee' : profile.name}'
                    ' · Employee',
          ),
          const SizedBox(height: 24),
          if (profile == null) ...[
            const DetailRow(
              icon: Icons.badge_outlined,
              title: 'Employee ID',
              subtitle: 'EMP-1042',
            ),
            const SizedBox(height: 12),
            const DetailRow(
              icon: Icons.apartment_outlined,
              title: 'Department',
              subtitle: 'Roads Department, Lahore',
            ),
          ] else
            DetailRow(
              icon: Icons.mail_outline,
              title: 'Email',
              subtitle: profile.email,
            ),
          const SizedBox(height: 28),
          if (_error != null) ...[
            InfoBanner(
              title: 'Could not sign out',
              body: _error!,
              icon: Icons.error_outline,
              warning: true,
            ),
            const SizedBox(height: 16),
          ],
          SecondaryButton(
            label: _busy ? 'Signing out…' : 'Sign out',
            loading: _busy,
            onPressed: _busy ? null : _signOut,
          ),
        ],
      ),
    );
  }
}
