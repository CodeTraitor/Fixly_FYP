# Fixly

AI-powered civic issue detection, deduplication, and routing for Punjab, Pakistan.

Citizens report potholes, garbage, sewage leaks, and damaged streetlights through
live-camera automatic detection or manual photo + GPS reports. Reports are
deduplicated into major incidents, routed by category and locality to simulated
departments (TMA / WASA / LESCO), tracked, and closed only after authority
evidence and citizen verification (or reopened).

## Stack

- **Mobile:** Flutter / Dart (citizen + authority)
- **Backend:** Firebase Auth, Firestore, Storage, Cloud Functions (Node.js)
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
| `firebase/` | Cloud Functions and Firebase configuration |
| `docs/` | Proposal, architecture, and evaluation notes |
| `wireframes/` | Python/PIL scripts rendering the mobile and web UI mockups (36 mobile + 23 web screens) |

## Team

- Supervisor: Mr. Waqar Ahmad — Riphah International University, Sahiwal Campus
- M. Mahad Akbar — CV / ML: dataset pipeline, detector training and export
- Mirza M. Waris Ali — team member
- M. Kamran — team member

## Status

Proposal approved with minor changes (post-defense revision v2.0). UI wireframes complete (36 mobile + 23 web screens); mobile and web
interfaces built with mock data, backend/AI wiring next.
