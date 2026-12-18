import {describe, expect, it} from 'vitest';
import {createFlags, restFlagLoader, type FlagRow} from './flags';
import {localStack} from './local-stack';
import {runJob, type RunStore} from './pipeline/run';

describe('createFlags', () => {
  const rows: FlagRow[] = [
    {key: 'ai.enabled', workspace_id: null, enabled: true, value: null},
    {key: 'ai.enabled', workspace_id: 'ws-1', enabled: false, value: null},
  ];

  it('a workspace row overrides the global one; no row means null', async () => {
    const flag = createFlags(async () => rows);
    expect(await flag('ai.enabled')).toEqual({enabled: true, value: null});
    expect(await flag('ai.enabled', 'ws-1')).toEqual({enabled: false, value: null});
    expect(await flag('ai.enabled', 'ws-2')).toEqual({enabled: true, value: null});
    expect(await flag('alerts.enabled')).toBeNull();
  });

  it('reads the table once per ttl', async () => {
    let loads = 0;
    let clock = 0;
    const flag = createFlags(async () => (loads++, rows), 30_000, () => clock);
    await flag('ai.enabled');
    clock = 29_999;
    await flag('ai.enabled');
    expect(loads).toBe(1);
    clock = 30_000;
    await flag('ai.enabled');
    expect(loads).toBe(2);
  });
});

// TST-194: flipping a flag in the real table changes what the next job run does, with no deploy.
describe('TST-194 with the real feature_flags table', () => {
  const {url, key, rest} = localStack();
  const store: RunStore = {start: async () => 'run', finish: async () => {}};

  it('the next run after a flip takes the other path', async () => {
    const flagKey = `test.flip_${crypto.randomUUID().replaceAll('-', '')}`;
    expect((await rest('feature_flags', {method: 'POST', body: JSON.stringify({key: flagKey, enabled: false})})).ok).toBe(true);

    const job = () => runJob('test-flagged', async () => {
      const flag = createFlags(restFlagLoader(url, key)); // a new reader per run, as jobs do
      return {items_in: 1, items_out: (await flag(flagKey))?.enabled ? 1 : 0, items_failed: 0, cost_usd: 0};
    }, store, () => {});

    expect((await job()).items_out).toBe(0);
    expect((await rest(`feature_flags?key=eq.${flagKey}`, {method: 'PATCH', body: JSON.stringify({enabled: true})})).ok).toBe(true);
    expect((await job()).items_out).toBe(1);
    await rest(`feature_flags?key=eq.${flagKey}`, {method: 'DELETE'});
  });
});
