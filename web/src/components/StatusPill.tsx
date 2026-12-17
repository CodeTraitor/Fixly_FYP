function tone(status: string): string {
  const s = status.toLowerCase();
  if (/(auto-assigned|assigned to|verified|active|automatic|on duty|approved)/.test(s)) return 'green';
  if (/(field assigned|in progress|invited)/.test(s)) return 'blue';
  if (/(awaiting|review needed|escalated|high|pending|open)/.test(s)) return 'amber';
  return 'grey';
}

export default function StatusPill({ status }: { status: string }) {
  return <span className={`pill pill-${tone(status)}`}>{status}</span>;
}
