import {describe, expect, it} from 'vitest';
import {createLogger, type LogFields} from './log';

function capture(base?: LogFields) {
  const lines: Record<string, unknown>[] = [];
  return {lines, log: createLogger(base, line => lines.push(JSON.parse(line)))};
}

describe('createLogger', () => {
  it('writes one JSON line with the base and event fields', () => {
    const {lines, log} = capture({job: 'collect', correlation_id: 'c1'});
    log('info', 'collected', {stage: 'fetch', duration_ms: 12});
    expect(lines).toHaveLength(1);
    expect(lines[0]).toMatchObject({level: 'info', msg: 'collected', job: 'collect', correlation_id: 'c1', stage: 'fetch', duration_ms: 12});
    expect(typeof lines[0].ts).toBe('string');
  });

  it('drops fields that are not on the list, even if a caller sneaks them in', () => {
    const {lines, log} = capture();
    log('info', 'x', {body: 'post text', email: 'a@test'} as LogFields);
    expect(Object.keys(lines[0]).sort()).toEqual(['level', 'msg', 'ts']);
  });

  it('masks emails and long tokens in msg and error', () => {
    const {lines, log} = capture();
    log('error', 'invite for e@test failed', {error: 'bad key sb_secret_N7UND0UgjKTVKUodkm0Hg_xSvEMPvz12'});
    expect(lines[0].msg).toBe('invite for [email] failed');
    expect(lines[0].error).toBe('bad key [token]');
  });
});
