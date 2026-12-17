import type { Navigate } from '../data';
import {
  adminMetrics, adminSeries, auditLog, complaints, departments, merges,
  observations, routingRules, staff,
} from '../data';
import Chart from '../components/Chart';
import DataTable from '../components/DataTable';
import Icon from '../components/Icon';
import MapPanel from '../components/MapPanel';
import MetricCard from '../components/MetricCard';
import StatusPill from '../components/StatusPill';
import { EvidencePhoto, Facts, GhostButton, PageHeader, Panel, PrimaryButton, Toolbar } from '../components/ui';

const go = (navigate: Navigate, page: string, id?: string) =>
  navigate({ workspace: 'admin', page, id });

export function AdminOverview({ navigate }: { navigate: Navigate }) {
  const icons = ['report', 'bolt', 'copy', 'alert'];
  const activity = [
    { icon: 'bolt', title: 'AI reviews pending', note: 'Two approvals required', count: 18, page: 'ai-review' },
    { icon: 'copy', title: 'Automatic merges', note: 'See score increases', count: 9, page: 'merges' },
    { icon: 'alert', title: 'Escalated complaints', note: 'Review overdue or disputed cases', count: 6, page: 'complaints' },
  ];
  return (
    <>
      <PageHeader title="System overview"
        subtitle="Monitor department activity, review exceptions, and track resolution."
        action={<PrimaryButton onClick={() => go(navigate, 'analytics')}>View analytics</PrimaryButton>} />
      <div className="metric-grid">
        {adminMetrics.map((m, i) => <MetricCard key={m.label} {...m} icon={icons[i]} />)}
      </div>
      <div className="split-2-1">
        <Panel title="Reports received" subtitle="Daily volume across all departments">
          <Chart {...adminSeries} />
        </Panel>
        <Panel title="Review and merge activity" subtitle="Review pending items and see automatic merges">
          <ul className="activity-list">
            {activity.map((a) => (
              <li key={a.page}>
                <button type="button" onClick={() => go(navigate, a.page)}>
                  <span className="activity-icon"><Icon name={a.icon} size={18} /></span>
                  <span className="activity-text"><strong>{a.title}</strong><small>{a.note}</small></span>
                  <strong className="activity-count">{a.count}</strong>
                  <span className="chevron">›</span>
                </button>
              </li>
            ))}
          </ul>
        </Panel>
      </div>
      <Panel title="Department activity">
        <DataTable
          columns={[
            { header: 'Department', render: (d) => <strong>{d.name}</strong> },
            { header: 'Open', render: (d) => d.open },
            { header: 'In progress', render: (d) => d.inProgress },
            { header: 'Verified this week', render: (d) => d.verifiedWeek },
            { header: 'Status', render: (d) => <StatusPill status={d.status} /> },
          ]}
          rows={departments}
          onRowClick={() => go(navigate, 'departments')} />
      </Panel>
    </>
  );
}

export function Departments() {
  return (
    <>
      <PageHeader title="Departments" subtitle="Municipal departments receiving routed Fixly reports."
        action={<PrimaryButton>Add department</PrimaryButton>} />
      <Panel title="All departments">
        <Toolbar placeholder="Search departments" filterLabel="All cities" />
        <DataTable
          columns={[
            { header: 'Department', render: (d) => <strong>{d.name}</strong> },
            { header: 'City', render: (d) => d.city },
            { header: 'Officer', render: (d) => d.officer },
            { header: 'Open', render: (d) => d.open },
            { header: 'Verified this week', render: (d) => d.verifiedWeek },
            { header: 'Status', render: (d) => <StatusPill status={d.status} /> },
          ]}
          rows={departments}
          footer={`${departments.length} active departments`} />
      </Panel>
    </>
  );
}

export function StaffAccess({ navigate }: { navigate: Navigate }) {
  return (
    <>
      <PageHeader title="Staff & access" subtitle="Roles are approved by administration — never self-selected."
        action={<PrimaryButton>Invite staff</PrimaryButton>} />
      <Panel title="Staff members">
        <Toolbar placeholder="Search staff" filterLabel="All roles" />
        <DataTable
          columns={[
            { header: 'Name', render: (s) => <strong>{s.name}</strong> },
            { header: 'Staff ID', render: (s) => s.id },
            { header: 'Role', render: (s) => s.role },
            { header: 'Department', render: (s) => s.department },
            { header: 'Access', render: (s) => s.access },
            { header: 'Status', render: (s) => <StatusPill status={s.status} /> },
          ]}
          rows={staff}
          onRowClick={(s) => go(navigate, 'edit-access', s.id)}
          footer={`${staff.length} staff members`} />
      </Panel>
    </>
  );
}

export function EditAccess({ navigate, id }: { navigate: Navigate; id?: string }) {
  const member = staff.find((s) => s.id === id) ?? staff[1];
  return (
    <>
      <PageHeader title="Edit staff access" subtitle={`${member.name} · ${member.id}`} />
      <Panel title="Access details">
        <form className="form-grid" onSubmit={(e) => { e.preventDefault(); go(navigate, 'staff'); }}>
          <label>Role
            <select defaultValue={member.role}>
              <option>System administrator</option>
              <option>Department officer</option>
              <option>AI reviewer</option>
            </select>
          </label>
          <label>Department
            <select defaultValue={member.department}>
              {departments.map((d) => <option key={d.name}>{d.name}</option>)}
              <option>Administration</option>
            </select>
          </label>
          <label>Access level
            <select defaultValue={member.access}>
              <option>Full access</option>
              <option>Department workspace</option>
              <option>AI review</option>
              <option>Read only</option>
            </select>
          </label>
          <label>Status
            <select defaultValue={member.status}>
              <option>Active</option>
              <option>Invited</option>
              <option>Suspended</option>
            </select>
          </label>
          <div className="button-row">
            <button type="submit" className="btn-primary">Save changes</button>
            <GhostButton onClick={() => go(navigate, 'staff')}>Cancel</GhostButton>
          </div>
        </form>
        <p className="muted">Interface preview — changes are not saved yet.</p>
      </Panel>
    </>
  );
}

export function LocalityRouting() {
  return (
    <>
      <PageHeader title="Locality routing"
        subtitle="Category and locality decide which department receives a report."
        action={<PrimaryButton>Add routing rule</PrimaryButton>} />
      <div className="split-2-1">
        <Panel title="Routing rules">
          <DataTable
            columns={[
              { header: 'Locality', render: (r) => <strong>{r.locality}</strong> },
              { header: 'Category', render: (r) => r.category },
              { header: 'Department', render: (r) => r.department },
              { header: 'Priority', render: (r) => <StatusPill status={r.priority} /> },
              { header: 'Status', render: (r) => <StatusPill status={r.status} /> },
            ]}
            rows={routingRules} />
        </Panel>
        <Panel title="Coverage" subtitle="Lahore localities with active routing">
          <MapPanel />
        </Panel>
      </div>
    </>
  );
}

export function AiReviewQueue({ navigate }: { navigate: Navigate }) {
  return (
    <>
      <PageHeader title="AI review"
        subtitle="Above 45%: automatic department assignment. At 45% or below: two approvals required." />
      <div className="metric-grid three">
        <MetricCard label="First review" value={11} note="First decision pending" icon="report" strong />
        <MetricCard label="Second review" value={7} note="First decision recorded" icon="shield" />
        <MetricCard label="Auto-assigned today" value={42} note="AI confidence above 45%" icon="bolt" />
      </div>
      <Panel title="Observations">
        <Toolbar placeholder="Search observations" filterLabel="All review stages" />
        <DataTable
          columns={[
            { header: 'Observation', render: (o) => <strong>{o.id}</strong> },
            { header: 'AI suggestion', render: (o) => o.suggestion },
            { header: 'Confidence', render: (o) => `${o.confidence}%` },
            { header: 'Reviews', render: (o) => o.reviews },
            { header: 'Routing status', render: (o) => <StatusPill status={o.status} /> },
          ]}
          rows={observations}
          onRowClick={(o) => go(navigate, o.stage === 'second' ? 'review-second' : 'review-first', o.id)}
          footer={`${observations.length} observations shown`} />
      </Panel>
    </>
  );
}

export function AiReviewDetail({ navigate, id, stage }: {
  navigate: Navigate; id?: string; stage: 'first' | 'second';
}) {
  const obs = observations.find((o) => o.id === id)
    ?? observations.find((o) => o.stage === stage) ?? observations[0];
  const isFirst = stage === 'first';
  return (
    <>
      <PageHeader title={isFirst ? 'First AI review' : 'Second AI review'}
        subtitle={`${obs.id} · AI suggests ${obs.suggestion} in ${obs.locality} at ${obs.confidence}% confidence.`} />
      <div className="split-1-1">
        <Panel title="Observation evidence">
          <EvidencePhoto label={`${obs.captured} · ${obs.locality}`} />
        </Panel>
        <Panel title="Review decision">
          <Facts rows={[
            ['AI suggestion', obs.suggestion],
            ['Confidence', `${obs.confidence}% (threshold 45%)`],
            ['Reviews so far', obs.reviews],
            ['Captured', obs.captured],
            ['If approved', isFirst ? 'Moves to second review' : 'Assigned to Roads Department, severity score issued'],
          ]} />
          <div className="button-row">
            <PrimaryButton onClick={() => go(navigate, 'ai-review')}>
              {isFirst ? 'Approve — send to second review' : 'Approve and assign'}
            </PrimaryButton>
            <GhostButton onClick={() => go(navigate, 'ai-review')}>Reject observation</GhostButton>
          </div>
          <p className="muted">Two independent approvals are required at or below 45% confidence.</p>
        </Panel>
      </div>
    </>
  );
}

export function MergeHistory({ navigate }: { navigate: Navigate }) {
  return (
    <>
      <PageHeader title="Merge history"
        subtitle="Duplicate reports of the same issue merged into one incident (within 100 m)." />
      <Panel title="Automatic merges">
        <Toolbar placeholder="Search merged issues" filterLabel="All merges" />
        <DataTable
          columns={[
            { header: 'Merge', render: (m) => <strong>{m.id}</strong> },
            { header: 'Issue', render: (m) => m.issue },
            { header: 'Locality', render: (m) => m.locality },
            { header: 'Reports merged', render: (m) => m.reportsMerged },
            { header: 'Severity', render: (m) => `${m.severityBefore} → ${m.severityAfter}/100` },
            { header: 'When', render: (m) => m.when },
            { header: 'Status', render: (m) => <StatusPill status={m.status} /> },
          ]}
          rows={merges}
          onRowClick={(m) => go(navigate, 'merge-details', m.id)}
          footer={`${merges.length} recent merges`} />
      </Panel>
    </>
  );
}

export function MergeDetails({ navigate, id }: { navigate: Navigate; id?: string }) {
  const merge = merges.find((m) => m.id === id) ?? merges[0];
  return (
    <>
      <PageHeader title="Merged issue"
        subtitle={`${merge.issue} in ${merge.locality} — severity increased after merging.`} />
      <div className="split-1-1">
        <Panel title="Evidence">
          <EvidencePhoto label={`Merged evidence · ${merge.when}`} />
        </Panel>
        <Panel title="Merge facts">
          <Facts rows={[
            ['Merge ID', merge.id],
            ['Reports merged', merge.reportsMerged],
            ['Severity before', `${merge.severityBefore}/100`],
            ['Severity after', `${merge.severityAfter}/100`],
            ['Distance rule', 'Same category within 100 m'],
            ['Status', <StatusPill status={merge.status} />],
          ]} />
          <div className="button-row">
            <GhostButton onClick={() => go(navigate, 'merges')}>Back to merge history</GhostButton>
          </div>
        </Panel>
      </div>
    </>
  );
}

export function Complaints({ navigate }: { navigate: Navigate }) {
  return (
    <>
      <PageHeader title="Complaints & escalations"
        subtitle="Citizen complaints about handling, and overdue cases needing action." />
      <div className="metric-grid three">
        <MetricCard label="Escalations" value={6} note="3 need action today" icon="alert" strong />
        <MetricCard label="Open complaints" value={14} note="Across 4 departments" icon="report" />
        <MetricCard label="Resolved this week" value={9} note="Median response 1.8 days" icon="check" />
      </div>
      <Panel title="Complaint queue">
        <Toolbar placeholder="Search complaints" filterLabel="All priorities" />
        <DataTable
          columns={[
            { header: 'Complaint', render: (c) => <strong>{c.id}</strong> },
            { header: 'Subject', render: (c) => c.subject },
            { header: 'Department', render: (c) => c.department },
            { header: 'Age', render: (c) => c.age },
            { header: 'Priority', render: (c) => <StatusPill status={c.priority} /> },
            { header: 'Status', render: (c) => <StatusPill status={c.status} /> },
          ]}
          rows={complaints}
          onRowClick={(c) => go(navigate, 'escalation', c.id)}
          footer={`${complaints.length} complaints shown`} />
      </Panel>
    </>
  );
}

export function EscalationDetail({ navigate, id }: { navigate: Navigate; id?: string }) {
  const complaint = complaints.find((c) => c.id === id) ?? complaints[0];
  return (
    <>
      <PageHeader title="Escalation detail" subtitle={`${complaint.id} · ${complaint.subject}`} />
      <Panel title="Case facts">
        <Facts rows={[
          ['Department', complaint.department],
          ['Age', complaint.age],
          ['Priority', <StatusPill status={complaint.priority} />],
          ['Status', <StatusPill status={complaint.status} />],
        ]} />
        <form className="form-grid single" onSubmit={(e) => { e.preventDefault(); go(navigate, 'complaints'); }}>
          <label>Action note
            <textarea rows={3} placeholder="What should the department do next?" />
          </label>
          <div className="button-row">
            <button type="submit" className="btn-primary">Escalate to department officer</button>
            <GhostButton onClick={() => go(navigate, 'complaints')}>Back to complaints</GhostButton>
          </div>
        </form>
      </Panel>
    </>
  );
}

export function Analytics() {
  return (
    <>
      <PageHeader title="Analytics" subtitle="System-wide reporting, review, and resolution trends." />
      <div className="metric-grid">
        <MetricCard label="Reports this week" value={398} note="Up 12% on last week" icon="report" strong />
        <MetricCard label="Auto-assignment rate" value="81%" note="Confidence above 45%" icon="bolt" />
        <MetricCard label="Duplicate merges" value={37} note="Same issue within 100 m" icon="copy" />
        <MetricCard label="Median resolution" value="3.2 days" note="Report to verified closure" icon="clock" />
      </div>
      <div className="split-2-1">
        <Panel title="Reports received" subtitle="Daily volume across all departments">
          <Chart {...adminSeries} />
        </Panel>
        <Panel title="By department" subtitle="Open complaints share">
          <ul className="bar-list">
            {departments.map((d) => (
              <li key={d.name}>
                <span>{d.name}</span>
                <span className="bar"><span style={{ width: `${(d.open / 51) * 100}%` }} /></span>
                <strong>{d.open}</strong>
              </li>
            ))}
          </ul>
        </Panel>
      </div>
    </>
  );
}

export function AuditLog() {
  return (
    <>
      <PageHeader title="Audit log" subtitle="Every automated and manual action, in order." />
      <Panel title="Recent activity">
        <Toolbar placeholder="Search audit log" filterLabel="All actors" />
        <DataTable
          columns={[
            { header: 'When', render: (a) => a.when },
            { header: 'Actor', render: (a) => <strong>{a.actor}</strong> },
            { header: 'Action', render: (a) => a.action },
            { header: 'Target', render: (a) => a.target },
          ]}
          rows={auditLog}
          footer={`${auditLog.length} entries shown`} />
      </Panel>
    </>
  );
}
