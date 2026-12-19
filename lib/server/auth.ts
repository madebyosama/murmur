import 'server-only';
import {cookies} from 'next/headers';
import {redirect} from 'next/navigation';
import {supabaseServer} from './supabase';
import {WORKSPACE_COOKIE} from './safe-next';

export type Me = {id: string; email: string};
export type Workspace = {id: string; name: string; role: 'owner' | 'member'};

// The signed-in user, verified (getClaims checks the token's signature), or a redirect to sign-in.
export async function currentUser(): Promise<Me> {
  const supabase = await supabaseServer();
  const {data} = await supabase.auth.getClaims();
  const claims = data?.claims;
  if (!claims?.sub) redirect('/sign-in');
  return {id: claims.sub, email: String(claims.email ?? '')};
}

// The user's workspaces, and the one they're working in: the cookie's choice if they still belong
// to it, else their oldest. RLS limits the query to their own memberships.
export async function workspaces(): Promise<{me: Me; all: Workspace[]; current: Workspace}> {
  const me = await currentUser();
  const supabase = await supabaseServer();
  const {data, error} = await supabase
    .from('workspace_members')
    .select('role, created_at, workspaces (id, name)')
    .eq('user_id', me.id)
    .order('created_at');
  if (error) throw new Error(`Could not load your workspaces: ${error.message}`);
  const all = data.flatMap(m => (m.workspaces ? [{id: m.workspaces.id, name: m.workspaces.name, role: m.role as Workspace['role']}] : []));
  // shortcut: every signed-up user gets a workspace (ADR-023); a user who left all of theirs sees this error until "create workspace" exists.
  if (all.length === 0) throw new Error('You are not in any workspace');
  const chosen = (await cookies()).get(WORKSPACE_COOKIE)?.value;
  return {me, all, current: all.find(w => w.id === chosen) ?? all[0]};
}
