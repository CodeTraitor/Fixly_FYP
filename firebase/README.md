# Fixly Firebase

Firebase project: **fixly-39b04**

## Spark plan only — never Blaze

This project stays on the free **Spark** plan. Never upgrade to the Blaze
(pay-as-you-go) plan, and never enable anything that requires it. Only two
Firebase services are used:

- **Firebase Authentication** (email/password)
- **Cloud Firestore**

**Cloud Storage and Cloud Functions are not used** (both effectively require
Blaze for this project). Evidence photos and any server-side logic must be
handled without them — locally or in the clients — unless this decision is
explicitly revisited.

## Files

| File | Purpose |
| --- | --- |
| `firebase/firestore.rules` | Firestore security rules (roles, departments) |
| `firebase/firestore.indexes.json` | Firestore indexes (none yet) |
| `firebase.json` (repo root) | Rules/indexes paths + emulator ports |
| `.firebaserc` (repo root) | Default project: `fixly-39b04` |

The web app's Firebase config lives in `web/src/firebase.ts`. That config
(apiKey, appId, …) is public by design for web apps; access is controlled by
Authentication plus the security rules, not by hiding the config.

## Data model

### `users/{uid}`

One document per account, document ID = the Firebase Auth UID:

| Field | Type | Notes |
| --- | --- | --- |
| `name` | string | Display name |
| `email` | string | Same email as the Auth account |
| `role` | string | `admin`, `officer`, `employee`, or `citizen` |
| `department` | string | Required for `officer`/`employee` (e.g. `Roads`); omit for `admin`/`citizen`. Must match the `department` value on reports exactly. |
| `createdAt` | timestamp | When the account was created |

Roles decide access:

- `admin` → web administration workspace; full read/write on reports;
  only role that can create/update/delete `users` documents.
- `officer` / `employee` → web department workspace; read/update reports
  whose `department` matches their own.
- `citizen` → mobile app only; creates reports with `citizenId` = own UID
  and reads own reports. No dashboard access.

### `reports/{reportId}`

Civic issue reports. The rules rely on two fields: `citizenId` (the
reporting citizen's UID) and `department` (the department the report is
routed to). Other fields (category, GPS, status, …) are added by the apps.

## Creating accounts (administrator)

There is no public sign-up for dashboard accounts. The administrator creates
every account in the [Firebase console](https://console.firebase.google.com/)
for project `fixly-39b04`:

1. **Authentication → Users → Add user**: enter the email and a temporary
   password, then create the user.
2. Copy the new user's **UID** from the users table.
3. **Firestore Database → Data → Start collection** (first time) or open the
   `users` collection → **Add document**.
4. Set the **Document ID** to the copied UID (not auto-ID).
5. Add the fields from the table above: `name`, `email`, `role`,
   `department` (officer/employee only), and `createdAt` (timestamp).
6. Save, then give the person their email + temporary password. They sign in
   on the web dashboard and land in the workspace for their role.

### First admin (bootstrap)

The rules only let an existing admin write `users` documents, so the very
first admin cannot be created from the app. Create it exactly as above in
the Firebase console — console access bypasses the security rules. Use
`role: admin` and no `department` field. After that, that admin account can
sign in to the dashboard.

## Deploying the security rules

With the [Firebase CLI](https://firebase.google.com/docs/cli) installed and
logged in (`firebase login`), from the repo root:

```bash
firebase deploy --only firestore:rules
```

(`.firebaserc` already selects `fixly-39b04`; add `--project fixly-39b04`
to be explicit.)

Alternatively, paste the contents of `firebase/firestore.rules` into
**Firestore Database → Rules** in the Firebase console and click Publish.

## Local emulators

For local development without touching the live project, run the Auth and
Firestore emulators from the repo root:

```bash
firebase emulators:start --only auth,firestore
```

- Auth emulator: `http://127.0.0.1:9099`
- Firestore emulator: `http://127.0.0.1:8080`
- Emulator UI: enabled (URL printed on startup, usually
  `http://127.0.0.1:4000`)

Then point the web app at them:

```bash
cd web
VITE_FIREBASE_EMULATORS=true npm run dev
```

Create test accounts in the emulator UI (Authentication → Add user, then a
matching `users/{uid}` document in the Firestore emulator) the same way as
in the console steps above. Emulator data is local only and disappears when
the emulators stop (unless exported with `--export-on-exit`).
