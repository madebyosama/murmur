'use server';
import {headers} from 'next/headers';
import {redirect} from 'next/navigation';
import {supabaseServer} from '@/lib/server/supabase';
import {originOf, safeNext} from '@/lib/server/safe-next';

export type LinkState = {sentTo?: string; error?: string};

// The link back from the email or Google, to this same deployment.
async function callbackUrl(next: string) {
  return `${originOf(await headers())}/auth/callback?next=${encodeURIComponent(safeNext(next))}`;
}

export async function sendLink(_prev: LinkState, form: FormData): Promise<LinkState> {
  const email = String(form.get('email') ?? '').trim().toLowerCase();
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return {error: 'Enter an email address, like you@example.com'};
  const supabase = await supabaseServer();
  const {error} = await supabase.auth.signInWithOtp({
    email,
    options: {emailRedirectTo: await callbackUrl(String(form.get('next') ?? '/'))},
  });
  // Supabase's own wording names the cause (rate limit, sending failed); show it rather than guess.
  if (error) return {error: `We couldn't send the link: ${error.message}`};
  return {sentTo: email};
}

// Button value -> Supabase provider. Claude is a custom OIDC provider (ADR-024, T-028).
const PROVIDERS = {google: 'google', claude: 'custom:claude'} as const;

export async function signInWithProvider(form: FormData) {
  const name = String(form.get('provider'));
  if (!(name in PROVIDERS)) redirect('/sign-in');
  const key = name as keyof typeof PROVIDERS;
  const supabase = await supabaseServer();
  const {data, error} = await supabase.auth.signInWithOAuth({
    provider: PROVIDERS[key],
    options: {redirectTo: await callbackUrl(String(form.get('next') ?? '/'))},
  });
  if (error || !data.url) redirect(`/sign-in?error=${key}`);
  redirect(data.url);
}
