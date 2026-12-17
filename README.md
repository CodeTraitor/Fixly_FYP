# Fixly

AI-powered civic issue detection, deduplication, and routing for Punjab, Pakistan.

Citizens report potholes, garbage, sewage leaks, and damaged streetlights through
live-camera automatic detection or manual photo + GPS reports. Reports are
deduplicated into major incidents, routed by category and locality to simulated
departments (TMA / WASA / LESCO), tracked, and closed only after authority
evidence and citizen verification (or reopened).

## Stack

- **Mobile:** Flutter / Dart (citizen + authority)
- **Backend:** Firebase Auth + Cloud Firestore (project `fixly-39b04`, Spark
  free plan only — no Blaze, no Cloud Storage, no Cloud Functions)
- **Detection:** YOLOv8n fine-tuned in Python (PyTorch / Ultralytics), exported
  to LiteRT / TFLite for on-device inference — pothole first
- **Deduplication:** frame-level suppression + category / GPS / time matching
  with distance filtering

## Repository layout

| Folder | Contents |
| --- | --- |
| `app/` | Flutter mobile app (citizen + field employee interface) |
| `web/` | React + TypeScript dashboards (department + system admin) |
| `ml/` | Dataset pipeline, detector training and export |
| `firebase/` | Firestore security rules, indexes, and Firebase setup notes (`firebase.json` + `.firebaserc` at repo root) |
| `docs/` | Proposal, architecture, and evaluation notes |
| `wireframes/` | Python/PIL scripts rendering the mobile and web UI mockups (36 mobile + 23 web screens) |

## Team

- Supervisor: Mr. Waqar Ahmad — Riphah International University, Sahiwal Campus
- M. Mahad Akbar — CV / ML: dataset pipeline, detector training and export
- Mirza M. Waris Ali — team member
- M. Kamran — team member

## Status

Proposal approved with minor changes (post-defense revision v2.0). UI wireframes complete (36 mobile + 23 web screens); mobile and web
interfaces built. Firebase is connected (Auth + Firestore, Spark plan):
the web dashboards use real email/password sign-in with role-based
workspace routing (`users/{uid}` role: admin / officer / employee), and
Firestore security rules live in `firebase/`. Reports, tasks, and other
dashboard/mobile content are still mock data; live data and AI wiring next.
