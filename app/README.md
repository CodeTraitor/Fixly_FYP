# Fixly mobile app (Flutter)

Interface build of Fixly — AI-powered civic issue detection, deduplication,
and routing for Punjab. This is the **UI only**: all data is mock data matching
the wireframe mockups in `../wireframes/`, and no backend, Firebase, camera,
GPS, or AI model is wired yet.

## Run

```bash
flutter pub get
flutter run
```

Requires Flutter with Dart SDK `>=3.0.0 <4.0.0`. The only packages are the
Flutter SDK and `cupertino_icons`.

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
  widgets.dart            Logo, buttons, status pills, report card, tabs,
                          road placeholder (CustomPaint), banners, detail rows
  screens/
    auth.dart             Splash, sign-in (citizen/employee), sign-up, reset
    citizen.dart          Citizen shell (Home/Reports/Account), home,
                          my reports with tabs, account
    dashcam.dart          Dashcam ready, live detection, session summary
    photo_report.dart     Photo capture, AI review, report sent
    report_details.dart   Report details incl. severity / in-review states
    employee.dart         Employee shell (Tasks/Account), task list,
                          task details + repair proof, account
```

## Flows

- **Citizen:** splash → sign-in → home → start dashcam (ready → live mock
  detection overlay → summary) or report with a photo (capture → AI review →
  sent). My Reports lists FL-1044 (queued), FL-1043 (assigned, severity
  72/100), OBS-2179 (in review), FL-1038 (sync blocked) with
  All/Queued/Synced/Blocked tabs; each opens report details.
- **Employee:** sign-in with the Employee tab → assigned tasks → task details
  → start repair → attach repair proof → submit for verification.

## Not wired yet

Firebase Auth/Firestore/Storage, on-device detection model, real camera/GPS,
offline queue sync, and department routing are later milestones. Mock models
in `lib/models.dart` are shaped to become the Firestore document models.

> Note: launcher icons and the Gradle wrapper jar are not in Git. After
> pulling, run `flutter create --platforms=android .` once to regenerate
> them (this preserves `lib/`), then `flutter pub get` and `flutter run`.
