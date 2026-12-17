# Fixly mobile app (Flutter)

Fixly — AI-powered civic issue detection, deduplication, and routing for
Punjab. Firebase Auth and the real reports flow (photo/manual submit, My
Reports, citizen verification, employee tasks) are wired to Cloud Firestore
(project fixly-39b04, Spark plan: no Storage/Functions). The dashcam flow,
camera/GPS and the AI model are still mock/placeholder.

## Run

```bash
flutter pub get
flutter run
```

Requires Flutter with Dart SDK `>=3.0.0 <4.0.0`. Packages: `cupertino_icons`,
`firebase_core`, `firebase_auth`, `cloud_firestore`.

> Note: this folder contains the Dart source and project config. If your
> checkout has no `android/` platform folder yet, generate it once with
> `flutter create --platforms=android .` inside `app/` (it will not overwrite
> `lib/`), then run as above.

## Structure

```
lib/
  main.dart               App entry, MaterialApp + theme
  theme.dart              Design system colors + ThemeData
  models.dart             Report / RepairTask models + mock data
  services/
    auth_service.dart     Injectable AuthService (Firebase impl + fakes in tests)
    report_service.dart   Injectable ReportService: create/watch/update
                          Firestore reports, routing + status mapping
  widgets.dart            Logo, buttons, status pills, report card, tabs,
                          road placeholder (CustomPaint), banners, detail rows
  screens/
    auth.dart             Splash, sign-in (citizen/employee), sign-up, reset
    citizen.dart          Citizen shell (Home/Reports/Account), home,
                          my reports with tabs, account
    dashcam.dart          Dashcam ready, live detection, session summary
    photo_report.dart     Photo capture, AI review, report sent
    report_details.dart   Report details, history timeline, verify/reopen
    employee.dart         Employee shell (Tasks/Account), task list,
                          task details + repair proof, account
```

## Flows

- **Citizen:** splash → sign-in → home → start dashcam (ready → live mock
  detection overlay → summary; dashcam does not create reports yet) or report
  with a photo (capture → AI review → sent, or "report manually" when the AI
  finds nothing). Sending creates a real `reports/{id}` document auto-routed
  to the category's department. My Reports streams the citizen's own reports
  with All/Active/Awaiting/Verified tabs and search; details show the history
  timeline and Verify/Reopen when a repair awaits verification.
- **Employee:** sign-in with the Employee tab → live tasks assigned to the
  employee → task details → start repair (`in_progress`) → attach repair
  proof (placeholder) → submit for verification
  (`awaiting_verification`).

## Not wired yet

On-device detection model, real camera/GPS, photo upload (no Storage on the
Spark plan, so `photoUrl` stays null), offline queue sync, and dashcam report
creation are later milestones. Screens pumped without an injected service
(screenshots/tests) show mock data and never touch Firebase.

> Note: launcher icons and the Gradle wrapper jar are not in Git. After
> pulling, run `flutter create --platforms=android .` once to regenerate
> them (this preserves `lib/`), then `flutter pub get` and `flutter run`.
