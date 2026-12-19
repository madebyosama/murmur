'use server';
import {cookies} from 'next/headers';
import {redirect} from 'next/navigation';
import {workspaces} from './auth';
import {WORKSPACE_COOKIE} from './safe-next';
import {supabaseServer} from './supabase';

export async function switchWorkspace(id: string) {
  const {all} = await workspaces();
  if (!all.some(w => w.id === id)) throw new Error('You are not in that workspace');
  (await cookies()).set(WORKSPACE_COOKIE, id, {path: '/', sameSite: 'lax', httpOnly: true, secure: true, maxAge: 31_536_000});
  redirect('/');
}

export async function signOut() {
  const supabase = await supabaseServer();
  await supabase.auth.signOut();
  redirect('/sign-in');
}
