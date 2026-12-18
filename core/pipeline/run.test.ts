import {execFileSync} from 'node:child_process';
import {describe, expect, it} from 'vitest';
import {restRunStore, runJob, type RunResult, type RunStore} from './run';

function fakeStore() {
  const finished: RunResult[] = [];
  const store: RunStore = {start: async () => 'run-1', finish: async (_id, result) => void finished.push(result)};
  return {store, finished};
}
const quiet = () => {};

describe('runJob', () => {
  it('records an ok run with its counts', async () => {
    const {store, finished} = fakeStore();
    await runJob('collect', async () => ({items_in: 3, items_out: 2, items_failed: 1, cost_usd: 0.01}), store, quiet);
    expect(finished).toEqual([{items_in: 3, items_out: 2, items_failed: 1, cost_usd: 0.01, status: 'ok'}]);
  });

  it('records a failed run with a scrubbed reason, then throws the error on', async () => {
    const {store, finished} = fakeStore();
    const lines: string[] = [];
    await expect(runJob('collect', async () => { throw new Error('HN timed out for e@test'); }, store, l => lines.push(l)))
      .rejects.toThrow('HN timed out');
    expect(finished[0]).toMatchObject({status: 'failed', error: 'HN timed out for [email]'});
    expect(JSON.parse(lines[0])).toMatchObject({level: 'error', job: 'collect', error: 'HN timed out for [email]'});
  });
});

// TST-030 (first part), against the local Supabase stack that `verify` already needs.
describe('runJob with the real job_runs table', () => {
  const env = Object.fromEntries(
    execFileSync(process.execPath, ['node_modules/supabase/dist/supabase.js', 'status', '-o', 'env'], {encoding: 'utf8', timeout: 30_000})
      .split('\n').map(line => line.match(/^(\w+)="(.*)"$/)).filter(m => m !== null).map(m => [m[1], m[2]]),
  );

  it('a failing fake job leaves a failed job_runs row that says why', async () => {
    const store = restRunStore(env.API_URL, env.SERVICE_ROLE_KEY);
    const job = `test-failing-${crypto.randomUUID()}`;
    await expect(runJob(job, async () => { throw new Error('fake failure'); }, store, quiet)).rejects.toThrow();
    const res = await fetch(`${env.API_URL}/rest/v1/job_runs?job=eq.${job}&select=status,error,finished_at`, {
      headers: {apikey: env.SERVICE_ROLE_KEY, authorization: `Bearer ${env.SERVICE_ROLE_KEY}`},
      signal: AbortSignal.timeout(10_000),
    });
    const rows = await res.json();
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({status: 'failed', error: 'fake failure'});
    expect(rows[0].finished_at).not.toBeNull();
  });
});
