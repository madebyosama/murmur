import {describe, expect, it} from 'vitest';
import {originOf, safeNext} from './safe-next';

describe('safeNext', () => {
  it('keeps a path on this site', () => {
    expect(safeNext('/settings/members?x=1')).toBe('/settings/members?x=1');
  });
  it('sends anything that could leave the site home', () => {
    for (const bad of ['//evil.com', '/\\evil.com', 'https://evil.com', 'evil.com', '', null, undefined]) {
      expect(safeNext(bad)).toBe('/');
    }
  });
});

describe('originOf', () => {
  it('prefers the forwarded host and protocol (Vercel)', () => {
    expect(originOf(new Headers({host: 'internal', 'x-forwarded-host': 'murmur.vercel.app', 'x-forwarded-proto': 'https'}))).toBe('https://murmur.vercel.app');
  });
  it('falls back to the Host header locally', () => {
    expect(originOf(new Headers({host: '127.0.0.1:3000'}))).toBe('http://127.0.0.1:3000');
  });
});
