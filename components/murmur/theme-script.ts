// D6 (ADR-006): the one place that decides the theme. The cookie holds an override, light or dark;
// no cookie means follow the system. The script runs in <head> before first paint, sets data-theme on
// <html>, follows system changes, and exposes itself as window.murmurApplyTheme for ThemeSwitch.
export const THEME_COOKIE = 'murmur-theme';
export const THEME_OVERRIDE = /(?:^|; )murmur-theme=(light|dark)(?:;|$)/;

export const themeScript = `(function(){var d=document.documentElement,q=matchMedia("(prefers-color-scheme: dark)");function a(){var m=document.cookie.match(${THEME_OVERRIDE});d.setAttribute("data-theme",m?m[1]:q.matches?"dark":"light")}a();q.addEventListener("change",a);window.murmurApplyTheme=a})()`;
