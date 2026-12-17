import { useState } from 'react';
import type { Route, Workspace } from './data';
import Sidebar from './components/Sidebar';
import SignIn from './pages/SignIn';
import {
  Assignment, DepartmentOverview, DepartmentReports, Employees,
  MaintenanceMap, ReportDetails, VerificationQueue, VerifyRepair,
} from './pages/Department';
import {
  AdminOverview, AiReviewDetail, AiReviewQueue, Analytics, AuditLog,
  Complaints, Departments, EditAccess, EscalationDetail, LocalityRouting,
  MergeDetails, MergeHistory, StaffAccess,
} from './pages/Admin';

const pageTitles: Record<string, string> = {
  overview: 'Overview', reports: 'Reports', 'report-details': 'Report details',
  assignment: 'Assignment', map: 'Maintenance map', employees: 'Field employees',
  verification: 'Repair verification', 'verify-repair': 'Verify repair',
  departments: 'Departments', staff: 'Staff & access', 'edit-access': 'Edit access',
  routing: 'Locality routing', 'ai-review': 'AI review',
  'review-first': 'First AI review', 'review-second': 'Second AI review',
  merges: 'Merge history', 'merge-details': 'Merge details',
  complaints: 'Complaints', escalation: 'Escalation', analytics: 'Analytics',
  audit: 'Audit log',
};

export default function App() {
  const [signedIn, setSignedIn] = useState(false);
  const [route, setRoute] = useState<Route>({ workspace: 'department', page: 'overview' });

  if (!signedIn) {
    return (
      <SignIn onSignIn={(workspace: Workspace) => {
        setRoute({ workspace, page: 'overview' });
        setSignedIn(true);
      }} />
    );
  }

  const isDept = route.workspace === 'department';

  return (
    <div className="app-shell">
      <Sidebar route={route} navigate={setRoute} onSignOut={() => setSignedIn(false)} />
      <div className="main-column">
        <header className="topbar">
          <span className="breadcrumb">
            {isDept ? 'Department workspace' : 'Administration'}
            <span className="breadcrumb-sep">›</span>
            <strong>{pageTitles[route.page] ?? route.page}</strong>
          </span>
          <span className="topbar-date">25 Nov 2026</span>
        </header>
        <main className="content">
          {isDept ? (
            <>
              {route.page === 'overview' && <DepartmentOverview navigate={setRoute} />}
              {route.page === 'reports' && <DepartmentReports navigate={setRoute} />}
              {route.page === 'report-details' && <ReportDetails navigate={setRoute} id={route.id} />}
              {route.page === 'assignment' && <Assignment navigate={setRoute} id={route.id} />}
              {route.page === 'map' && <MaintenanceMap navigate={setRoute} />}
              {route.page === 'employees' && <Employees navigate={setRoute} />}
              {route.page === 'verification' && <VerificationQueue navigate={setRoute} />}
              {route.page === 'verify-repair' && <VerifyRepair navigate={setRoute} id={route.id} />}
            </>
          ) : (
            <>
              {route.page === 'overview' && <AdminOverview navigate={setRoute} />}
              {route.page === 'departments' && <Departments />}
              {route.page === 'staff' && <StaffAccess navigate={setRoute} />}
              {route.page === 'edit-access' && <EditAccess navigate={setRoute} id={route.id} />}
              {route.page === 'routing' && <LocalityRouting />}
              {route.page === 'ai-review' && <AiReviewQueue navigate={setRoute} />}
              {route.page === 'review-first' && <AiReviewDetail navigate={setRoute} id={route.id} stage="first" />}
              {route.page === 'review-second' && <AiReviewDetail navigate={setRoute} id={route.id} stage="second" />}
              {route.page === 'merges' && <MergeHistory navigate={setRoute} />}
              {route.page === 'merge-details' && <MergeDetails navigate={setRoute} id={route.id} />}
              {route.page === 'complaints' && <Complaints navigate={setRoute} />}
              {route.page === 'escalation' && <EscalationDetail navigate={setRoute} id={route.id} />}
              {route.page === 'analytics' && <Analytics />}
              {route.page === 'audit' && <AuditLog />}
            </>
          )}
        </main>
      </div>
    </div>
  );
}
