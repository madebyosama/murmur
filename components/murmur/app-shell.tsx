import {Suspense, type ReactNode} from 'react';
import {BreadcrumbTrail} from '@/components/quartz/ui/breadcrumb';
import {switchWorkspace, signOut} from '@/lib/server/account-actions';
import {workspaces} from '@/lib/server/auth';
import {AccountMenu} from './account-menu';

// Quartz's page shell without its sidebar: the registry has no Sidebar component (OD-18, docs/handoff.md).
// Top bar with the breadcrumb (never the h1) and the account menu, then the list page container.
export function AppShell({crumbs, children}: {crumbs: {label: string; href?: string}[]; children: ReactNode}) {
  return (
    <div className="flex min-h-dvh flex-col">
      <header className="sticky top-0 z-10 flex h-(--topbar) shrink-0 items-center justify-between gap-2 bg-page px-(--gutter-sm) sm:px-(--gutter)">
        <BreadcrumbTrail items={crumbs} />
        {/* The session is read per request, so it streams in after the static shell. */}
        <Suspense>
          <Account />
        </Suspense>
      </header>
      <main className="mx-auto flex w-full max-w-(--container) flex-col gap-6 px-(--gutter-sm) py-6 sm:px-(--gutter)">
        {children}
      </main>
    </div>
  );
}

async function Account() {
  const {me, all, current} = await workspaces();
  return <AccountMenu email={me.email} workspaces={all} currentId={current.id} onSwitch={switchWorkspace} onSignOut={signOut} />;
}
