'use server';
import {refresh} from 'next/cache';
import {cookies, headers} from 'next/headers';
import {redirect} from 'next/navigation';
import {workspaces} from '@/lib/server/auth';
import {originOf, WORKSPACE_COOKIE} from '@/lib/server/safe-next';
import {supabaseServer} from '@/lib/server/supabase';

// Each action works on the current workspace only. The database functions (T-007) check who is
// asking and enforce the rules (owners only, never the last owner); their messages are shown as-is.

export type InviteState = {link?: string; email?: string; error?: string};

export async function invite(_prev: InviteState, form: FormData): Promise<InviteState> {
  const email = String(form.get('email') ?? '').trim().toLowerCase();
  const role = form.get('role') === 'owner' ? 'owner' : 'member';
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return {error: 'Enter an email address, like teammate@example.com'};
  const {current} = await workspaces();
  const supabase = await supabaseServer();
  const {data: token, error} = await supabase.rpc('invite_member', {ws: current.id, invitee_email: email, invitee_role: role});
  if (error) return {error: error.message};
  return {link: `${originOf(await headers())}/invite/${token}`, email};
}

export async function setRole(userId: string, role: 'owner' | 'member'): Promise<{error?: string}> {
  const {current} = await workspaces();
  const supabase = await supabaseServer();
  const {error} = await supabase.rpc('set_member_role', {ws: current.id, target: userId, new_role: role});
  if (error) return {error: error.message};
  refresh();
  return {};
}

export async function removeMember(userId: string): Promise<{error?: string}> {
  const {me, current} = await workspaces();
  const supabase = await supabaseServer();
  const {error} = await supabase.rpc('remove_member', {ws: current.id, target: userId});
  if (error) return {error: error.message};
  if (userId === me.id) {
    (await cookies()).delete(WORKSPACE_COOKIE);
    redirect('/'); // you left: back to one of your other workspaces
  }
  refresh();
  return {};
}
