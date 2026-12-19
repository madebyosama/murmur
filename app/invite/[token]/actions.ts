'use server';
import {cookies} from 'next/headers';
import {redirect} from 'next/navigation';
import {WORKSPACE_COOKIE} from '@/lib/server/safe-next';
import {supabaseServer} from '@/lib/server/supabase';

export async function acceptInvite(token: string): Promise<{error?: string}> {
  const supabase = await supabaseServer();
  // accept_invite checks the link is real, unused, unexpired and meant for this user's email.
  const {data: workspaceId, error} = await supabase.rpc('accept_invite', {invite_token: token});
  if (error) return {error: error.message};
  (await cookies()).set(WORKSPACE_COOKIE, workspaceId, {path: '/', sameSite: 'lax', httpOnly: true, secure: true, maxAge: 31_536_000});
  redirect('/settings/members');
}
