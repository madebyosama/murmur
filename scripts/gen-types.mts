// `npm run gen:types`: write TypeScript types for the LOCAL Supabase database to core/database.types.ts.
// Needs the local stack running (`npx supabase start`). The file is written only when the CLI succeeds,
// so a failed run never leaves an empty or partial types file behind.
import { execFileSync } from "node:child_process";
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";

const OUT = join("core", "database.types.ts");
const CLI = join("node_modules", "supabase", "dist", "supabase.js");

let types: string;
try {
  types = execFileSync(process.execPath, [CLI, "gen", "types", "--lang=typescript"], {
    encoding: "utf8",
    timeout: 60_000,
    stdio: ["ignore", "pipe", "inherit"],
  });
} catch {
  console.error("gen:types: the Supabase CLI failed (is the local stack running? `npx supabase start`).");
  process.exit(1);
}
if (types.trim() === "") {
  console.error("gen:types: the Supabase CLI returned no types; nothing written.");
  process.exit(1);
}
mkdirSync(dirname(OUT), { recursive: true });
writeFileSync(OUT, types);
console.log(`gen:types: wrote ${OUT}`);
