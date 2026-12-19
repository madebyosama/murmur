export const WORKSPACE_COOKIE = 'murmur-ws';

// This deployment's own address as the browser sees it (preview, production or local). Vercel sets
// the forwarded headers; Next's request.url can name a different host (localhost for 127.0.0.1),
// and a redirect to another host loses the session cookie.
export function originOf(h: Headers): string {
  return `${h.get('x-forwarded-proto') ?? 'http'}://${h.get('x-forwarded-host') ?? h.get('host')}`;
}

// Where to go after signing in. Only a path on this site: "//evil.com" or "/\evil.com" would
// leave it (an open redirect), so anything else goes home.
export function safeNext(next: string | null | undefined): string {
  return next && next.startsWith('/') && !next.startsWith('//') && !next.startsWith('/\\') ? next : '/';
}
