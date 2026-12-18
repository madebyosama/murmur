'use client';

import {useSyncExternalStore} from 'react';
import {SegmentedControl, SegmentedControlItem} from '@/components/quartz/ui/segmented-control';
import {THEME_COOKIE, THEME_OVERRIDE} from './theme-script';

declare global {
  interface Window {
    murmurApplyTheme?: () => void;
  }
}

const listeners = new Set<() => void>();
const subscribe = (listener: () => void) => {
  listeners.add(listener);
  return () => void listeners.delete(listener);
};
const readChoice = () => document.cookie.match(THEME_OVERRIDE)?.[1] ?? 'system';

// The D6 override (System, Light, Dark). It only writes the cookie; theme-script.ts applies it.
export function ThemeSwitch() {
  const choice = useSyncExternalStore(subscribe, readChoice, () => 'system');

  function choose(next: string) {
    document.cookie =
      next === 'light' || next === 'dark'
        ? `${THEME_COOKIE}=${next}; path=/; max-age=31536000; samesite=lax`
        : `${THEME_COOKIE}=; path=/; max-age=0`;
    window.murmurApplyTheme?.();
    listeners.forEach(listener => listener());
  }

  return (
    <SegmentedControl aria-label="Theme" value={choice} onValueChange={choose}>
      <SegmentedControlItem value="system">System</SegmentedControlItem>
      <SegmentedControlItem value="light">Light</SegmentedControlItem>
      <SegmentedControlItem value="dark">Dark</SegmentedControlItem>
    </SegmentedControl>
  );
}
