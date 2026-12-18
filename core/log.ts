// Structured logs (NFR-015, docs/architecture.md#observability): one JSON line per event.
// Only the fields below can be logged, so post text, emails and tokens have no field to go in;
// msg and error are also scrubbed of anything shaped like an email address or a long token.

export type LogLevel = 'debug' | 'info' | 'warn' | 'error';
export type LogFields = {
  job?: string;
  correlation_id?: string;
  item_id?: string;
  stage?: string;
  duration_ms?: number;
  error?: string;
};
const FIELDS = ['job', 'correlation_id', 'item_id', 'stage', 'duration_ms', 'error'] as const;

const EMAIL = /[^\s@"'<>]+@[^\s@"'<>]+/g;
const TOKEN = /[A-Za-z0-9_\-]{32,}/g; // API keys, invite tokens, JWT parts
export const redact = (text: string) => text.replace(EMAIL, '[email]').replace(TOKEN, '[token]');

export type Logger = (level: LogLevel, msg: string, fields?: LogFields) => void;

// `base` fields go on every line (e.g. the job and its correlation_id).
export function createLogger(base: LogFields = {}, write: (line: string) => void = console.log): Logger {
  return (level, msg, fields = {}) => {
    const all: LogFields = {...base, ...fields};
    const line: Record<string, string | number> = {ts: new Date().toISOString(), level, msg: redact(msg)};
    for (const key of FIELDS) {
      const value = all[key];
      if (value !== undefined) line[key] = typeof value === 'string' ? redact(value) : value;
    }
    write(JSON.stringify(line));
  };
}
