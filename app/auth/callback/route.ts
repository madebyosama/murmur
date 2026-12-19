import type {EmailOtpType} from '@supabase/supabase-js';
import {NextResponse, type NextRequest} from 'next/server';
import {supabaseServer} from '@/lib/server/supabase';
import {originOf, safeNext} from '@/lib/server/safe-next';

// Where a sign-in lands. Three shapes:
// - ?token_hash=&type=  from our magic-link email template: works even if opened in another browser.
// - ?code=              from Google, Claude, or Supabase's default email link: same browser only (PKCE).
// - ?error=             the provider refused (declined, or not a test user while in testing).
export async function GET(request: NextRequest) {
  const params = request.nextUrl.searchParams;
  const next = safeNext(params.get('next'));
  const supabase = await supabaseServer();

  const tokenHash = params.get('token_hash');
  const code = params.get('code');
  const {error} = tokenHash
    ? await supabase.auth.verifyOtp({token_hash: tokenHash, type: (params.get('type') ?? 'email') as EmailOtpType})
    : code
      ? await supabase.auth.exchangeCodeForSession(code)
      : {error: {message: 'missing'}};

  const origin = originOf(request.headers);
  if (params.has('error')) return NextResponse.redirect(`${origin}/sign-in?error=denied`);
  return NextResponse.redirect(`${origin}${error ? '/sign-in?error=link' : next}`);
}
