import { useState } from 'react';
import type { Workspace } from '../data';
import { Brand } from '../components/Icon';

export default function SignIn({ onSignIn }: { onSignIn: (workspace: Workspace) => void }) {
  const [workspace, setWorkspace] = useState<Workspace>('department');
  return (
    <main className="sign-in">
      <section className="sign-in-card">
        <Brand />
        <h1>Welcome back</h1>
        <p>Sign in to the department or administration workspace.</p>
        <div className="workspace-toggle" role="tablist" aria-label="Workspace">
          <button type="button" role="tab" aria-selected={workspace === 'department'}
            className={workspace === 'department' ? 'active' : ''}
            onClick={() => setWorkspace('department')}>Department</button>
          <button type="button" role="tab" aria-selected={workspace === 'admin'}
            className={workspace === 'admin' ? 'active' : ''}
            onClick={() => setWorkspace('admin')}>Administration</button>
        </div>
        <form onSubmit={(e) => { e.preventDefault(); onSignIn(workspace); }}>
          <label>
            Email
            <input type="email" required placeholder={workspace === 'department' ? 'nadia.raza@roads.fixly.pk' : 'sara.khan@fixly.pk'} />
          </label>
          <label>
            Password
            <input type="password" required placeholder="••••••••" />
          </label>
          <button type="submit" className="btn-primary wide">Sign in</button>
        </form>
        <p className="sign-in-note">Interface preview — authentication is not wired to a backend yet.</p>
      </section>
    </main>
  );
}
