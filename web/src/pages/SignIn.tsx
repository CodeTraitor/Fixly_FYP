import { useState } from 'react';
import type { Workspace } from '../data';
import { Brand } from '../components/Icon';

export default function SignIn({ onSignIn }: { onSignIn: (workspace: Workspace) => void }) {
  const [email, setEmail] = useState('');
  return (
    <main className="sign-in">
      <section className="sign-in-card">
        <Brand />
        <h1>Welcome back</h1>
        <p>Sign in with your department or administration account. Your workspace is set by your account role.</p>
        <form onSubmit={(e) => {
          e.preventDefault();
          const normalized = email.trim().toLowerCase();
          const workspace: Workspace =
            normalized === 'sara.khan@fixly.pk' || normalized.includes('admin')
              ? 'admin'
              : 'department';
          onSignIn(workspace);
        }}>
          <label>
            Email
            <input type="email" required placeholder="nadia.raza@roads.fixly.pk"
              value={email} onChange={(e) => setEmail(e.target.value)} />
          </label>
          <label>
            Password
            <input type="password" required placeholder="••••••••" />
          </label>
          <button type="submit" className="btn-primary wide">Sign in</button>
        </form>
        <p className="sign-in-note">
          Demo accounts — department: nadia.raza@roads.fixly.pk · administration: sara.khan@fixly.pk
        </p>
        <p className="sign-in-note">Interface preview — authentication is not wired to a backend yet.</p>
      </section>
    </main>
  );
}
