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

Then open the URL Vite prints (usually http://localhost:5173). Pick the
Department or Administration workspace on the sign-in screen — sign-in is a
preview only, any email/password works.

Production build:

```bash
npm run build
npm run preview
```

## Structure

```text
web/
├── index.html
├── src/
│   ├── main.tsx            Entry point
│   ├── App.tsx             State-based routing between workspaces/pages
│   ├── data.ts             Mock data (reports, departments, reviews, …)
│   ├── styles.css          Design system (dark green / lime / paper)
│   ├── components/         Sidebar, MetricCard, DataTable, StatusPill,
│   │                       Chart (SVG), MapPanel (SVG placeholder), ui helpers
│   └── pages/
│       ├── SignIn.tsx      Workspace picker + sign-in form
│       ├── Department.tsx  Overview, reports, details, assignment,
│       │                   maintenance map, employees, repair verification
│       └── Admin.tsx       Overview, departments, staff & access, locality
│                           routing, AI review (two approvals), merge history,
│                           complaints/escalations, analytics, audit log
```

## Status

Interface only. All data is mock data in `src/data.ts` mirroring the
wireframes (Roads Department, FL-1043 severity 72/100, AI review threshold
45% with two approvals, automatic merges within 100 m, …). No backend or
Firebase is wired yet; authentication, live reports, real maps, and evidence
photos land with the backend integration. The map and evidence images are
SVG/CSS placeholders — no external map, chart, font, or CDN dependencies.
