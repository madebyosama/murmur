import type {ReactNode} from 'react';
import {BreadcrumbTrail} from '@/components/quartz/ui/breadcrumb';

// Quartz's page shell without its sidebar: the registry has no Sidebar component (OD-18, docs/handoff.md).
// Top bar with the breadcrumb (never the h1), then the list page container.
export function AppShell({crumbs, children}: {crumbs: {label: string; href?: string}[]; children: ReactNode}) {
  return (
    <div className="flex min-h-dvh flex-col">
      <header className="sticky top-0 z-10 flex h-(--topbar) shrink-0 items-center gap-2 bg-page px-(--gutter-sm) sm:px-(--gutter)">
        <BreadcrumbTrail items={crumbs} />
      </header>
      <main className="mx-auto flex w-full max-w-(--container) flex-col gap-6 px-(--gutter-sm) py-6 sm:px-(--gutter)">
        {children}
      </main>
    </div>
  );
}
