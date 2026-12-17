import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fixly/models.dart';
import 'package:fixly/theme.dart';
import 'package:fixly/screens/auth.dart';
import 'package:fixly/screens/citizen.dart';
import 'package:fixly/screens/dashcam.dart';
import 'package:fixly/screens/employee.dart';
import 'package:fixly/screens/photo_report.dart';
import 'package:fixly/screens/report_details.dart';
import 'package:fixly/screens/states.dart';

Future<void> loadFont() async {
  Future<ByteData> bytes(String path) async =>
      ByteData.view(File(path).readAsBytesSync().buffer);
  final roboto = FontLoader('Roboto')
    ..addFont(bytes('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'))
    ..addFont(bytes('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'));
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(bytes(
        '/home/hatch/workspace/tools/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Widget wrap(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildFixlyTheme(),
      home: Scaffold(body: child),
    );

void main() {
  setUpAll(loadFont);
  final screens = <String, Widget>{
    '01-splash': const SplashScreen(),
    '02-sign-in': const SignInScreen(),
    '03-citizen-home': const CitizenShell(),
    '04-dashcam-live': const DashcamLiveScreen(),
    '05-photo-ai-review': const PhotoAiReviewScreen(),
    '06-my-reports': const MyReportsScreen(),
    '07-report-details': ReportDetailsScreen(report: mockReports[1]),
    '08-employee-tasks': const EmployeeShell(),
    '09-task-details': TaskDetailsScreen(task: mockTasks.first),
    '10-camera-permission': const CameraPermissionScreen(),
    '11-location-permission': const LocationPermissionScreen(),
    '12-permission-recovery': const PermissionRecoveryScreen(),
    '13-waiting-gps': const DashcamWaitingGpsScreen(),
    '14-offline-ready': const DashcamOfflineReadyScreen(),
    '15-live-offline': const DashcamLiveOfflineScreen(),
    '16-dashcam-error': const DashcamErrorScreen(),
    '17-no-detection': const PhotoNoDetectionScreen(),
    '18-reports-empty': const MyReportsScreen(reports: []),
  };
  for (final entry in screens.entries) {
    testWidgets(entry.key, (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(wrap(entry.value));
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${entry.key}.png'),
      );
    });
  }
}
