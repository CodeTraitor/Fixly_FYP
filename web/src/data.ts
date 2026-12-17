// Mock data for the Fixly web interface.
// Values mirror the wireframe dashboards (web-01 … web-23). Sign-in is real
// Firebase Auth + Firestore (src/firebase.ts), but reports/tasks below are
// still mock: replace these exports with Firestore queries when live data
// is wired.

export type Workspace = 'department' | 'admin';

export interface Route {
  workspace: Workspace;
  page: string;
  id?: string;
}

export type Navigate = (route: Route) => void;

export interface Report {
  id: string;
  category: string;
  locality: string;
  source: 'Dashcam' | 'Photo';
  received: string;
  severity: number;
  status: string;
  confidence: number;
  gps: string;
  mergedReports: number;
  assignee?: string;
}

export const reports: Report[] = [
  { id: 'FL-1043', category: 'Pothole', locality: 'Model Town', source: 'Dashcam', received: 'Today, 9:38 AM', severity: 72, status: 'Auto-assigned', confidence: 92, gps: 'Model Town, Lahore · GPS ±12 m', mergedReports: 2 },
  { id: 'FL-1042', category: 'Pothole', locality: 'Model Town', source: 'Photo', received: 'Today, 9:32 AM', severity: 48, status: 'Field assigned', confidence: 88, gps: 'Model Town, Lahore · GPS ±9 m', mergedReports: 1, assignee: 'Ali Hassan' },
  { id: 'FL-1041', category: 'Pothole', locality: 'Garden Town', source: 'Dashcam', received: 'Today, 9:14 AM', severity: 65, status: 'In progress', confidence: 90, gps: 'Garden Town, Lahore · GPS ±14 m', mergedReports: 3, assignee: 'Bilal Ahmed' },
  { id: 'FL-1040', category: 'Pothole', locality: 'Township', source: 'Dashcam', received: 'Today, 8:56 AM', severity: 55, status: 'Auto-assigned', confidence: 84, gps: 'Township, Lahore · GPS ±11 m', mergedReports: 1 },
  { id: 'FL-1039', category: 'Pothole', locality: 'Model Town', source: 'Photo', received: 'Yesterday, 5:14 PM', severity: 60, status: 'Awaiting verification', confidence: 87, gps: 'Model Town, Lahore · GPS ±8 m', mergedReports: 2, assignee: 'Ali Hassan' },
  { id: 'FL-1037', category: 'Pothole', locality: 'Garden Town', source: 'Dashcam', received: 'Yesterday, 3:20 PM', severity: 42, status: 'Verified', confidence: 95, gps: 'Garden Town, Lahore · GPS ±10 m', mergedReports: 1, assignee: 'Usman Tariq' },
];

export const departmentMetrics = [
  { label: 'Auto-assigned', value: 18, note: 'Routed to Roads today', strong: true },
  { label: 'Needs field assignment', value: 7, note: 'Ready for a field employee' },
  { label: 'In progress', value: 12, note: 'Across 3 localities' },
  { label: 'To verify', value: 4, note: 'Repair photos attached' },
];

export const adminMetrics = [
  { label: 'Open complaints', value: 142, note: 'Across 4 active departments', strong: true },
  { label: 'AI reviews pending', value: 18, note: 'Confidence at or below 45%' },
  { label: 'Automatic merges', value: 9, note: 'Same issue within 100 m' },
  { label: 'Escalations', value: 6, note: '3 need action today' },
];

export const incomingSeries = {
  labels: ['19 Nov', '20 Nov', '21 Nov', '22 Nov', '23 Nov', '24 Nov', '25 Nov'],
  primary: [9, 12, 10, 16, 13, 18, 20],
};

export const adminSeries = {
  labels: ['19 Nov', '20 Nov', '21 Nov', '22 Nov', '23 Nov', '24 Nov', '25 Nov'],
  primary: [47, 53, 46, 61, 66, 74, 67],
  secondary: [28, 33, 27, 41, 44, 49, 42],
};

export interface Employee {
  id: string;
  name: string;
  area: string;
  activeTasks: number;
  completed: number;
  status: string;
}

export const employees: Employee[] = [
  { id: 'EMP-014', name: 'Ali Hassan', area: 'Model Town', activeTasks: 3, completed: 24, status: 'On duty' },
  { id: 'EMP-021', name: 'Bilal Ahmed', area: 'Garden Town', activeTasks: 2, completed: 19, status: 'On duty' },
  { id: 'EMP-009', name: 'Usman Tariq', area: 'Township', activeTasks: 1, completed: 31, status: 'On duty' },
  { id: 'EMP-027', name: 'Hamza Sheikh', area: 'Johar Town', activeTasks: 0, completed: 12, status: 'Off duty' },
];

export interface Department {
  name: string;
  city: string;
  open: number;
  inProgress: number;
  verifiedWeek: number;
  status: string;
  officer: string;
}

export const departments: Department[] = [
  { name: 'Roads Department', city: 'Lahore', open: 51, inProgress: 12, verifiedWeek: 24, status: 'Active', officer: 'Nadia Raza' },
  { name: 'Sanitation', city: 'Lahore', open: 36, inProgress: 15, verifiedWeek: 19, status: 'Active', officer: 'Imran Khalid' },
  { name: 'Street Lighting', city: 'Lahore', open: 29, inProgress: 10, verifiedWeek: 15, status: 'Active', officer: 'Ayesha Noor' },
  { name: 'Water & Sewerage', city: 'Lahore', open: 26, inProgress: 8, verifiedWeek: 11, status: 'Active', officer: 'Omar Farooq' },
];

export interface StaffMember {
  id: string;
  name: string;
  role: string;
  department: string;
  access: string;
  status: string;
}

export const staff: StaffMember[] = [
  { id: 'STF-001', name: 'Sara Khan', role: 'System administrator', department: 'Administration', access: 'Full access', status: 'Active' },
  { id: 'STF-014', name: 'Nadia Raza', role: 'Department officer', department: 'Roads Department', access: 'Department workspace', status: 'Active' },
  { id: 'STF-021', name: 'Imran Khalid', role: 'Department officer', department: 'Sanitation', access: 'Department workspace', status: 'Active' },
  { id: 'STF-033', name: 'Ayesha Noor', role: 'AI reviewer', department: 'Administration', access: 'AI review', status: 'Active' },
  { id: 'STF-041', name: 'Danish Ali', role: 'AI reviewer', department: 'Administration', access: 'AI review', status: 'Invited' },
];

export interface RoutingRule {
  locality: string;
  category: string;
  department: string;
  priority: string;
  status: string;
}

export const routingRules: RoutingRule[] = [
  { locality: 'Model Town', category: 'Pothole', department: 'Roads Department', priority: 'High', status: 'Active' },
  { locality: 'Garden Town', category: 'Pothole', department: 'Roads Department', priority: 'Normal', status: 'Active' },
  { locality: 'Township', category: 'Garbage', department: 'Sanitation', priority: 'Normal', status: 'Active' },
  { locality: 'Johar Town', category: 'Streetlight', department: 'Street Lighting', priority: 'Normal', status: 'Active' },
  { locality: 'Model Town', category: 'Sewage leak', department: 'Water & Sewerage', priority: 'High', status: 'Active' },
];

export interface Observation {
  id: string;
  suggestion: string;
  locality: string;
  confidence: number;
  reviews: string;
  status: string;
  stage: 'first' | 'second' | 'auto';
  captured: string;
}

export const observations: Observation[] = [
  { id: 'OBS-2180', suggestion: 'Pothole', locality: 'Model Town', confidence: 38, reviews: '0 of 2', status: 'First review needed', stage: 'first', captured: 'Today, 9:41 AM · Dashcam' },
  { id: 'OBS-2179', suggestion: 'Pothole', locality: 'Garden Town', confidence: 42, reviews: '1 of 2', status: 'Second review needed', stage: 'second', captured: 'Today, 9:26 AM · Dashcam' },
  { id: 'OBS-2172', suggestion: 'Pothole', locality: 'Township', confidence: 45, reviews: '0 of 2', status: 'First review needed', stage: 'first', captured: 'Today, 8:57 AM · Photo' },
  { id: 'OBS-2169', suggestion: 'Pothole', locality: 'Model Town', confidence: 92, reviews: 'Automatic', status: 'Assigned to Roads', stage: 'auto', captured: 'Today, 8:40 AM · Dashcam' },
];

export interface Merge {
  id: string;
  issue: string;
  locality: string;
  reportsMerged: number;
  severityBefore: number;
  severityAfter: number;
  when: string;
  status: string;
}

export const merges: Merge[] = [
  { id: 'MRG-309', issue: 'FL-1043 · Pothole', locality: 'Model Town', reportsMerged: 2, severityBefore: 56, severityAfter: 72, when: 'Today, 9:39 AM', status: 'Automatic' },
  { id: 'MRG-305', issue: 'FL-1041 · Pothole', locality: 'Garden Town', reportsMerged: 3, severityBefore: 49, severityAfter: 65, when: 'Today, 9:15 AM', status: 'Automatic' },
  { id: 'MRG-298', issue: 'FL-1039 · Pothole', locality: 'Model Town', reportsMerged: 2, severityBefore: 47, severityAfter: 60, when: 'Yesterday, 5:16 PM', status: 'Automatic' },
];

export interface Complaint {
  id: string;
  subject: string;
  department: string;
  age: string;
  priority: string;
  status: string;
}

export const complaints: Complaint[] = [
  { id: 'CMP-881', subject: 'Repair marked done but pothole remains', department: 'Roads Department', age: '2 days', priority: 'High', status: 'Escalated' },
  { id: 'CMP-874', subject: 'No update after assignment', department: 'Sanitation', age: '3 days', priority: 'Normal', status: 'Open' },
  { id: 'CMP-869', subject: 'Wrong locality on report', department: 'Roads Department', age: '4 days', priority: 'Normal', status: 'Open' },
  { id: 'CMP-860', subject: 'Streetlight still not working', department: 'Street Lighting', age: '5 days', priority: 'High', status: 'Escalated' },
];

export interface AuditEntry {
  when: string;
  actor: string;
  action: string;
  target: string;
}

export const auditLog: AuditEntry[] = [
  { when: 'Today, 9:39 AM', actor: 'System', action: 'Merged 2 reports, severity 56 → 72', target: 'FL-1043' },
  { when: 'Today, 9:39 AM', actor: 'System', action: 'Auto-assigned to Roads Department', target: 'FL-1043' },
  { when: 'Today, 9:20 AM', actor: 'Ayesha Noor', action: 'First AI review approved', target: 'OBS-2179' },
  { when: 'Today, 9:05 AM', actor: 'Nadia Raza', action: 'Assigned field employee Ali Hassan', target: 'FL-1042' },
  { when: 'Yesterday, 6:02 PM', actor: 'Sara Khan', action: 'Updated locality routing rule', target: 'Model Town' },
  { when: 'Yesterday, 4:11 PM', actor: 'System', action: 'Escalated overdue complaint', target: 'CMP-881' },
];
