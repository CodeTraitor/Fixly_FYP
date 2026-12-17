import type { Navigate, Route, Workspace } from '../data';
import Icon, { Brand } from './Icon';

interface NavItem { page: string; label: string; icon: string; match?: string[] }

const departmentNav: NavItem[] = [
  { page: 'overview', label: 'Overview', icon: 'home' },
  { page: 'reports', label: 'Reports', icon: 'report', match: ['reports', 'report-details', 'assignment'] },
  { page: 'map', label: 'Maintenance map', icon: 'map' },
  { page: 'employees', label: 'Field employees', icon: 'people' },
  { page: 'verification', label: 'Repair verification', icon: 'shield', match: ['verification', 'verify-repair'] },
];

const adminNav: NavItem[] = [
  { page: 'overview', label: 'Overview', icon: 'home' },
  { page: 'departments', label: 'Departments', icon: 'grid' },
  { page: 'staff', label: 'Staff & access', icon: 'people', match: ['staff', 'edit-access'] },
  { page: 'routing', label: 'Locality routing', icon: 'map' },
  { page: 'ai-review', label: 'AI review', icon: 'bolt', match: ['ai-review', 'review-first', 'review-second'] },
  { page: 'merges', label: 'Merge history', icon: 'copy', match: ['merges', 'merge-details'] },
  { page: 'complaints', label: 'Complaints', icon: 'report', match: ['complaints', 'escalation'] },
  { page: 'analytics', label: 'Analytics', icon: 'chart' },
  { page: 'audit', label: 'Audit log', icon: 'clock' },
];

export default function Sidebar({ route, navigate, onSignOut }: {
  route: Route; navigate: Navigate; onSignOut: () => void;
}) {
  const isDept = route.workspace === 'department';
  const nav = isDept ? departmentNav : adminNav;
  const other: Workspace = isDept ? 'admin' : 'department';
  return (
    <aside className="sidebar">
      <Brand light />
      <div className="sidebar-workspace">
        <strong>{isDept ? 'Roads Department' : 'System administration'}</strong>
        <span>{isDept ? 'Lahore · Department workspace' : 'Fixly administration'}</span>
      </div>
      <nav>
        {nav.map((item) => {
          const active = (item.match ?? [item.page]).includes(route.page);
          return (
            <button key={item.page} className={active ? 'nav-item active' : 'nav-item'}
              onClick={() => navigate({ workspace: route.workspace, page: item.page })}>
              <Icon name={item.icon} size={19} /> {item.label}
            </button>
          );
        })}
      </nav>
      <div className="sidebar-footer">
        <button className="switch-workspace"
          onClick={() => navigate({ workspace: other, page: 'overview' })}>
          Switch to {isDept ? 'administration' : 'department'}
        </button>
        <div className="sidebar-user">
          <span className="avatar">{isDept ? 'NR' : 'SK'}</span>
          <span>
            <strong>{isDept ? 'Nadia Raza' : 'Sara Khan'}</strong>
            <small>{isDept ? 'Department officer' : 'System administrator'}</small>
          </span>
        </div>
        <button className="sign-out" onClick={onSignOut}>Sign out</button>
      </div>
    </aside>
  );
}
