import { connection } from "next/server";
import { projectRef } from "@/lib/server/project-ref";

// GET /api/health: 200 if the Supabase API answers, 503 if not, plus which project this
// deployment uses (T-005: previews must say murmur-dev).
// shortcut: no DB-level check or job ages yet; the full probe (docs/architecture.md) comes with the watchdog in T-025.
export async function GET() {
  await connection(); // answer per request, never a build-time snapshot
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!url || !key) {
    return Response.json({ status: "misconfigured" }, { status: 503 });
  }
  // shortcut: plain fetch with a timeout; move to core/http when it exists (T-015).
  const up = await fetch(`${url}/rest/v1/`, {
    headers: { apikey: key },
    signal: AbortSignal.timeout(3000),
  }).then(
    (res) => res.ok,
    () => false,
  );
  return Response.json(
    { status: up ? "ok" : "down", project: projectRef(url) },
    { status: up ? 200 : 503 },
  );
}
