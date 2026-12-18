import {describe, expect, it} from 'vitest';
import {themeScript} from './theme-script';

// Runs the real inline script against a stub page and returns the data-theme it sets.
function run(cookie: string, systemDark: boolean) {
  let theme = '';
  let onSystemChange = () => {};
  const media = {matches: systemDark, addEventListener: (_: string, fn: () => void) => (onSystemChange = fn)};
  const page = {cookie, documentElement: {setAttribute: (_: string, value: string) => (theme = value)}};
  const win: {murmurApplyTheme?: () => void} = {};
  new Function('document', 'matchMedia', 'window', themeScript)(page, () => media, win);
  return {
    theme: () => theme,
    systemTurns: (dark: boolean) => ((media.matches = dark), onSystemChange()),
    setCookie: (value: string) => ((page.cookie = value), win.murmurApplyTheme?.()),
  };
}

describe('themeScript', () => {
  it('follows the system with no override', () => {
    const page = run('', true);
    expect(page.theme()).toBe('dark');
    page.systemTurns(false);
    expect(page.theme()).toBe('light');
  });
  it('keeps an override when the system changes', () => {
    const page = run('a=1; murmur-theme=dark', false);
    expect(page.theme()).toBe('dark');
    page.systemTurns(false);
    expect(page.theme()).toBe('dark');
  });
  it('applies a new choice when the switch asks', () => {
    const page = run('', false);
    page.setCookie('murmur-theme=dark');
    expect(page.theme()).toBe('dark');
  });
  it('ignores a look-alike cookie', () => {
    expect(run('xmurmur-theme=dark; murmur-theme=darkest', false).theme()).toBe('light');
  });
});
