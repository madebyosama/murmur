import {createServer, type RequestListener, type Server} from 'node:http';
import type {AddressInfo} from 'node:net';
import {afterEach, describe, expect, it} from 'vitest';
import {http, retryAfterMs, type Attempt} from './client';

const servers: Server[] = [];
afterEach(() => {
  for (const s of servers.splice(0)) {
    s.closeAllConnections();
    s.close();
  }
});

async function serve(handler: RequestListener) {
  const server = createServer(handler);
  servers.push(server);
  await new Promise<void>((r) => server.listen(0, '127.0.0.1', r));
  return `http://127.0.0.1:${(server.address() as AddressInfo).port}/`;
}

describe('http', () => {
  it('times out on a server that never answers (TST-100)', async () => {
    const url = await serve(() => {}); // hangs
    const started = Date.now();
    await expect(http(url, {timeoutMs: 200})).rejects.toMatchObject({name: 'TimeoutError'});
    expect(Date.now() - started).toBeLessThan(2000);
  });

  it('retries a timeout, then gives up with the error', async () => {
    const url = await serve(() => {});
    const attempts: Attempt[] = [];
    await expect(http(url, {timeoutMs: 100, retries: 2, baseDelayMs: 1, onAttempt: (a) => attempts.push(a)}))
      .rejects.toMatchObject({name: 'TimeoutError'});
    expect(attempts.map((a) => a.attempt)).toEqual([0, 1, 2]);
  });

  it('retries a 503 and returns the later success', async () => {
    let calls = 0;
    const url = await serve((_req, res) => {
      calls++;
      res.writeHead(calls === 1 ? 503 : 200).end(calls === 1 ? 'busy' : 'ok');
    });
    const attempts: Attempt[] = [];
    const res = await http(url, {timeoutMs: 1000, retries: 2, baseDelayMs: 1, onAttempt: (a) => attempts.push(a)});
    expect(await res.text()).toBe('ok');
    expect(attempts.map((a) => a.status)).toEqual([503, 200]);
  });

  it('does not retry a 404, nor anything when retries is 0', async () => {
    let calls = 0;
    const url = await serve((_req, res) => {
      calls++;
      res.writeHead(calls === 1 ? 404 : 503).end();
    });
    expect((await http(url, {timeoutMs: 1000, retries: 3})).status).toBe(404);
    expect((await http(url, {timeoutMs: 1000})).status).toBe(503);
    expect(calls).toBe(2);
  });

  it('returns a 429 at once when Retry-After is longer than 30 s', async () => {
    let calls = 0;
    const url = await serve((_req, res) => {
      calls++;
      res.writeHead(429, {'retry-after': '120'}).end();
    });
    expect((await http(url, {timeoutMs: 1000, retries: 3})).status).toBe(429);
    expect(calls).toBe(1);
  });

  it('refuses a missing timeout', async () => {
    await expect(http('http://127.0.0.1:1/', {timeoutMs: 0})).rejects.toThrow('timeoutMs');
  });
});

describe('retryAfterMs', () => {
  it('reads seconds and HTTP dates', () => {
    expect(retryAfterMs('3')).toBe(3000);
    expect(retryAfterMs(new Date(10_000).toUTCString(), 4_000)).toBe(6000);
    expect(retryAfterMs('soon')).toBeNull();
    expect(retryAfterMs(null)).toBeNull();
  });
});
