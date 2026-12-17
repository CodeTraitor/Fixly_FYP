# Fixly Web

Department and system-administration dashboards for Fixly, the AI-powered
civic issue detection, deduplication, and routing platform for Punjab.
Built with React + TypeScript + Vite, matching the wireframe dashboards
(`wireframes/` render scripts, screens web-01 … web-23).

## Run it

```bash
cd web
npm install
npm run dev
```

Then open the URL Vite prints (usually http://localhost:5173) and sign in
with a dashboard account (see below).

Production build:

```bash
npm run build
npm run preview
```

## Firebase

Connected to Firebase project **fixly-39b04** (Spark/free plan only — never
Blaze; no Cloud Storage, no Cloud Functions). Configuration is in
`src/firebase.ts`, which exports `auth` (Firebase Authentication) and `db`
(Cloud Firestore).

Sign-in is real email/password authentication. After sign-in the app reads
the account's Firestore `users/{uid}` document and routes by its `role`:

- `admin` → administration workspace
- `officer` / `employee` → department workspace
- `citizen`, or no `users/{uid}` document → signed back out with
  "This account does not have dashboard access"

The session persists: reloading while signed in with a valid role goes
straight to the workspace. Sign out in the sidebar ends the Firebase
session.

### Accounts

There is no public sign-up. Dashboard accounts are created by the
administrator in the Firebase console (Authentication → Add user, then a
matching `users/{uid}` document with `name`, `email`, `role`, and
`department` for officers/employees). Full steps, including first-admin
bootstrap and deploying the security rules, are in
[`../firebase/README.md`](../firebase/README.md).

### Local emulators

To develop against local Auth/Firestore emulators instead of the live
project, from the repo root:

```bash
firebase emulators:start --only auth,firestore
```

then run the web app with:

```bash
VITE_FIREBASE_EMULATORS=true npm run dev
```

## Structure

```text
web/
├── index.html
├── src/
│   ├── main.tsx            Entry point
│   ├── App.tsx             Auth session + routing between workspaces/pages
│   ├── firebase.ts         Firebase config; exports auth + db, role helpers
│   ├── data.ts             Mock data (reports, departments, reviews, …)
│   ├── styles.css          Design system (dark green / lime / paper)
│   ├── components/         Sidebar, MetricCard, DataTable, StatusPill,
│   │                       Chart (SVG), MapPanel (SVG placeholder), ui helpers
│   └── pages/
│       ├── SignIn.tsx      Firebase email/password sign-in
│       ├── Department.tsx  Overview, reports, details, assignment,
│       │                   maintenance map, employees, repair verification
│       └── Admin.tsx       Overview, departments, staff & access, locality
│                           routing, AI review (two approvals), merge history,
│                           complaints/escalations, analytics, audit log
```

## Status

Firebase Auth + Firestore are wired for sign-in and role-based workspace
routing. Dashboard content (reports, tasks, departments, reviews, …) is
still mock data in `src/data.ts` mirroring the wireframes (Roads
Department, FL-1043 severity 72/100, AI review threshold 45% with two
approvals, automatic merges within 100 m, …); live reports, real maps, and
evidence photos land with the next backend steps. The map and evidence
images are SVG/CSS placeholders — no external map, chart, or font
dependencies.
