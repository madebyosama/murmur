// Which Supabase project a deployment talks to, from its URL: "<ref>.supabase.co" gives the ref,
// anything else (the local stack on 127.0.0.1) gives "local".
export function projectRef(supabaseUrl: string): string {
  const host = new URL(supabaseUrl).hostname;
  return host.endsWith(".supabase.co") ? host.split(".")[0] : "local";
}
