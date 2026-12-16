// TST-150: the client bundle must not contain the name of any server-only env var.
// Server-only names come from .env.example (every name without NEXT_PUBLIC_), so the list is defined once.
// Run after `npm run build`: `npm run check:bundle`. Exits 1 on a leak or if there is nothing to check.
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";

export type BundleFile = { path: string; text: string };
export type Leak = { name: string; path: string };

const NAME_LINE = /^([A-Z][A-Z0-9_]*)=/;

export function serverEnvNames(envExample: string): string[] {
  return envExample
    .split(/\r?\n/)
    .map((line) => NAME_LINE.exec(line.trim())?.[1])
    .filter((name): name is string => name !== undefined && !name.startsWith("NEXT_PUBLIC_"));
}

export function findLeaks(files: BundleFile[], names: string[]): Leak[] {
  return files.flatMap((file) =>
    names.filter((name) => file.text.includes(name)).map((name) => ({ name, path: file.path })),
  );
}

function readTree(dir: string): BundleFile[] {
  return readdirSync(dir, { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) => {
      const path = join(entry.parentPath, entry.name);
      return { path, text: readFileSync(path, "utf8") };
    });
}

function main(): number {
  const names = serverEnvNames(readFileSync(".env.example", "utf8"));
  if (names.length === 0) {
    console.error("check:bundle: .env.example lists no server-only names; nothing to check against.");
    return 1;
  }
  let files: BundleFile[];
  try {
    files = readTree(join(".next", "static"));
  } catch {
    console.error("check:bundle: .next/static is missing. Run `npm run build` first.");
    return 1;
  }
  if (files.length === 0) {
    console.error("check:bundle: .next/static is empty. Run `npm run build` first.");
    return 1;
  }
  const leaks = findLeaks(files, names);
  for (const leak of leaks) console.error(`check:bundle: ${leak.name} appears in ${leak.path}`);
  if (leaks.length > 0) return 1;
  console.log(`check:bundle: ${files.length} client files, none contain any of ${names.length} server-only names.`);
  return 0;
}

if (import.meta.main) process.exitCode = main();
