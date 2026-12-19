// The only network client (architecture.md, NFR-013). Runs in Node and in Deno: web APIs only.
// Self-contained on purpose: Edge Functions import this file directly (ADR-010).

export type Attempt = {attempt: number; status?: number; error?: unknown; ms: number};

export type HttpOptions = RequestInit & {
  /** Per attempt. Required: no call without a timeout. */
  timeoutMs: number;
  /** Extra tries after a network error, timeout, 429 or 5xx. Default 0: only retry what is safe to repeat. */
  retries?: number;
  /** First backoff step; doubles each try, with full jitter. Default 500 ms. */
  baseDelayMs?: number;
  /** Called after every attempt: the breaker's input (T-024). */
  onAttempt?: (a: Attempt) => void;
};

const MAX_DELAY_MS = 30_000;
const retryable = (status: number) => status === 429 || status >= 500;
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

/** Seconds or HTTP date, in ms; null if absent or unreadable. */
export function retryAfterMs(header: string | null, now = Date.now()): number | null {
  if (!header) return null;
  const s = Number(header);
  if (Number.isFinite(s)) return Math.max(0, s * 1000);
  const at = Date.parse(header);
  return Number.isNaN(at) ? null : Math.max(0, at - now);
}

/**
 * fetch with a timeout on every attempt and optional retries. Returns the last response, even a
 * failing one (the caller decides what a 4xx means); throws the last error if no response came.
 * A Retry-After longer than 30 s is not waited for: the response is returned for the caller.
 */
export async function http(url: string | URL, options: HttpOptions): Promise<Response> {
  const {timeoutMs, retries = 0, baseDelayMs = 500, onAttempt, signal, ...init} = options;
  if (!(timeoutMs > 0)) throw new Error('http: timeoutMs must be above 0');
  for (let attempt = 0; ; attempt++) {
    const started = Date.now();
    const timeout = AbortSignal.timeout(timeoutMs);
    let wait: number | null;
    try {
      const res = await fetch(url, {...init, signal: signal ? AbortSignal.any([signal, timeout]) : timeout});
      onAttempt?.({attempt, status: res.status, ms: Date.now() - started});
      if (attempt >= retries || !retryable(res.status)) return res;
      wait = retryAfterMs(res.headers.get('retry-after'));
      if (wait !== null && wait > MAX_DELAY_MS) return res;
      await res.body?.cancel();
    } catch (error) {
      onAttempt?.({attempt, error, ms: Date.now() - started});
      // The caller's own abort is not retried.
      if (attempt >= retries || signal?.aborted) throw error;
      wait = null;
    }
    await sleep(wait ?? Math.random() * Math.min(MAX_DELAY_MS, baseDelayMs * 2 ** attempt));
  }
}
