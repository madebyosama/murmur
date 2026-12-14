import { defineConfig, globalIgnores } from "eslint/config";
import nextVitals from "eslint-config-next/core-web-vitals";
import nextTs from "eslint-config-next/typescript";

const eslintConfig = defineConfig([
  ...nextVitals,
  ...nextTs,
  // Override default ignores of eslint-config-next.
  globalIgnores([
    // Default ignores of eslint-config-next:
    ".next/**",
    "out/**",
    "build/**",
    "next-env.d.ts",
    // Quartz (layer 1) is installed, never edited; quartz.eslint.config.mjs holds it to its own rules.
    "components/quartz/**",
    "lib/quartz/**",
    "quartz.eslint.config.mjs",
  ]),
]);

export default eslintConfig;
