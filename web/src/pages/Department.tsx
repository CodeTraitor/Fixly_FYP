import type { Navigate, Report } from '../data';
import { departmentMetrics, employees, incomingSeries, reports } from '../data';
import Chart from '../components/Chart';
import DataTable from '../components/DataTable';
import MapPanel from '../components/MapPanel';
import MetricCard from '../components/MetricCard';
import StatusPill from '../components/StatusPill';
import { EvidencePhoto, Facts, GhostButton, PageHeader, Panel, PrimaryButton, Toolbar } from '../components/ui';

const go = (navigate: Navigate, page: string, id?: string) =>
  navigate({ workspace: 'department', page, id });

function reportColumns() {
  return [
    { header: 'Report', render: (r: Report) => <strong>{r.id} · {r.category}</strong> },
    { header: 'Locality', render: (r: Report) => r.locality },
    { header: 'Source', render: (r: Report) => r.source },
    { header: 'Received', render: (r: Report) => r.received },
    { header: 'Severity', render: (r: Report) => `${r.severity}/100` },
    { header: 'Status', render: (r: Report) => <StatusPill status={r.status} /> },
  ];
}

export function DepartmentOverview({ navigate }: { navigate: Navigate }) {
  const icons = ['report', 'people', 'road', 'shield'];
  return (
    <>
      <PageHeader title="Roads Department"
        subtitle="Review pothole reports and coordinate the field repair queue."
        action={<PrimaryButton onClick={() => go(navigate, 'reports')}>→ Open reports</PrimaryButton>} />
      <div className="metric-grid">
        {departmentMetrics.map((m, i) => <MetricCard key={m.label} {...m} icon={icons[i]} />)}
      </div>
      <div className="split-2-1">
        <Panel title="Incoming reports" subtitle="Reports received over the last 7 days">
          <Chart {...incomingSeries} />
        </Panel>
        <Panel title="Maintenance hotspots" subtitle="Nearby issues grouped for field planning">
          <MapPanel />
          <p className="highlight-note">Largest active group · Model Town</p>
        </Panel>
      </div>
      <Panel title="Recent reports">
        <DataTable columns={reportColumns()} rows={reports.slice(0, 3)}
          onRowClick={(r) => go(navigate, 'report-details', r.id)} />
      </Panel>
    </>
  );
}

export function DepartmentReports({ navigate }: { navigate: Navigate }) {
  return (
    <>
      <PageHeader title="Reports"
        subtitle="Track reports assigned to Roads and choose a field employee for each repair." />
      <Panel title="Department reports">
        <Toolbar placeholder="Search reports or localities" filterLabel="All statuses" />
        <DataTable columns={reportColumns()} rows={reports}
          onRowClick={(r) => go(navigate, 'report-details', r.id)}
          footer={`Showing ${reports.length} recent reports`} />
      </Panel>
    </>
  );
}

function findReport(id?: string): Report {
  return reports.find((r) => r.id === id) ?? reports[0];
}

export function ReportDetails({ navigate, id }: { navigate: Navigate; id?: string }) {
  const r = findReport(id);
  return (
    <>
      <PageHeader title={`${r.id} · ${r.category}`}
        subtitle="Auto-assigned report details from AI detection and locality routing."
        action={<PrimaryButton onClick={() => go(navigate, 'assignment', r.id)}>Assign field repair</PrimaryButton>} />
      <div className="split-1-1">
        <Panel title="Evidence">
          <EvidencePhoto label={`${r.source} evidence · ${r.received}`} />
        </Panel>
        <Panel title="Report facts">
          <Facts rows={[
            ['Status', <StatusPill status={r.status} />],
            ['Severity', `${r.severity}/100`],
            ['AI confidence', `${r.confidence}%`],
            ['Location', r.gps],
            ['Source', r.source],
            ['Received', r.received],
            ['Merged reports', r.mergedReports],
            ['Assigned to', r.assignee ?? 'Not yet assigned'],
          ]} />
          <div className="button-row">
            <GhostButton onClick={() => go(navigate, 'reports')}>Back to reports</GhostButton>
            <GhostButton onClick={() => go(navigate, 'map')}>View on map</GhostButton>
          </div>
        </Panel>
      </div>
    </>
  );
}

export function Assignment({ navigate, id }: { navigate: Navigate; id?: string }) {
  const r = findReport(id);
  return (
    <>
      <PageHeader title="Assign field repair"
        subtitle={`Choose a field employee for ${r.id} · ${r.category} in ${r.locality}.`} />
      <Panel title="Available field employees">
        <DataTable
          columns={[
            { header: 'Employee', render: (e) => <strong>{e.name}</strong> },
            { header: 'ID', render: (e) => e.id },
            { header: 'Area', render: (e) => e.area },
            { header: 'Active tasks', render: (e) => e.activeTasks },
            { header: 'Status', render: (e) => <StatusPill status={e.status} /> },
          ]}
          rows={employees}
          onRowClick={() => go(navigate, 'report-details', r.id)}
          footer="Selecting an employee assigns the repair (interface preview — not saved yet)." />
      </Panel>
    </>
  );
}

export function MaintenanceMap({ navigate }: { navigate: Navigate }) {
  return (
    <>
      <PageHeader title="Maintenance map"
        subtitle="Active issue groups across Roads Department localities."
        action={<PrimaryButton onClick={() => go(navigate, 'reports')}>→ Open reports</PrimaryButton>} />
      <Panel title="Lahore — active groups" subtitle="Largest active group · Model Town (4 reports)">
        <MapPanel tall />
      </Panel>
      <Panel title="Hotspots">
        <DataTable
          columns={[
            { header: 'Locality', render: (r) => <strong>{r.locality}</strong> },
            { header: 'Open reports', render: (r) => r.count },
            { header: 'Highest severity', render: (r) => `${r.severity}/100` },
          ]}
          rows={[
            { locality: 'Model Town', count: 4, severity: 72 },
            { locality: 'Garden Town', count: 3, severity: 65 },
            { locality: 'Township', count: 1, severity: 55 },
          ]} />
      </Panel>
    </>
  );
}

export function Employees({ navigate }: { navigate: Navigate }) {
  return (
    <>
      <PageHeader title="Field employees"
        subtitle="Department-issued employee IDs and current repair load."
        action={<PrimaryButton>Register employee</PrimaryButton>} />
      <Panel title="Employee roster">
        <Toolbar placeholder="Search employees" filterLabel="All areas" />
        <DataTable
          columns={[
            { header: 'Employee', render: (e) => <strong>{e.name}</strong> },
            { header: 'Employee ID', render: (e) => e.id },
            { header: 'Area', render: (e) => e.area },
            { header: 'Active tasks', render: (e) => e.activeTasks },
            { header: 'Completed', render: (e) => e.completed },
            { header: 'Status', render: (e) => <StatusPill status={e.status} /> },
          ]}
          rows={employees}
          onRowClick={() => go(navigate, 'assignment')}
          footer={`${employees.length} field employees`} />
      </Panel>
    </>
  );
}

export function VerificationQueue({ navigate }: { navigate: Navigate }) {
  const queue = reports.filter((r) => r.status === 'Awaiting verification' || r.status === 'Verified');
  return (
    <>
      <PageHeader title="Repair verification"
        subtitle="Compare repair evidence before a report can close." />
      <Panel title="Verification queue">
        <Toolbar placeholder="Search reports" filterLabel="Awaiting verification" />
        <DataTable columns={reportColumns()} rows={queue}
          onRowClick={(r) => go(navigate, 'verify-repair', r.id)}
          footer={`${queue.length} reports with repair evidence`} />
      </Panel>
    </>
  );
}

export function VerifyRepair({ navigate, id }: { navigate: Navigate; id?: string }) {
  const r = findReport(id ?? 'FL-1039');
  return (
    <>
      <PageHeader title="Verify repair"
        subtitle={`${r.id} · ${r.category} in ${r.locality} — compare before and after evidence.`} />
      <div className="split-1-1">
        <Panel title="Before">
          <EvidencePhoto label={`Reported · ${r.received}`} />
        </Panel>
        <Panel title="After">
          <EvidencePhoto label={`Repair proof · ${r.assignee ?? 'Field employee'}`} repaired />
        </Panel>
      </div>
      <Panel title="Decision">
        <Facts rows={[
          ['Status', <StatusPill status={r.status} />],
          ['Severity', `${r.severity}/100`],
          ['Location', r.gps],
        ]} />
        <div className="button-row">
          <PrimaryButton onClick={() => go(navigate, 'verification')}>Verify and close</PrimaryButton>
          <GhostButton onClick={() => go(navigate, 'verification')}>Reject — reopen report</GhostButton>
        </div>
        <p className="muted">Citizen confirmation still applies before final closure.</p>
      </Panel>
    </>
  );
}
