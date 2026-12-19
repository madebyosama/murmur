import {Suspense} from 'react';
import {PageHeader, PageHeaderContent, PageHeaderDescription, PageHeaderRow, PageHeaderTitle} from '@/components/quartz/ui/page-header';
import {currentUser} from '@/lib/server/auth';
import {AcceptForm} from './accept-form';

// Signed-out visitors are sent to /sign-in by proxy.ts and come back here afterwards.
export default function InvitePage({params}: PageProps<'/invite/[token]'>) {
  return (
    <main className="mx-auto flex w-full max-w-overlay-sm flex-col gap-6 px-(--gutter-sm) py-20">
      <PageHeader>
        <PageHeaderRow>
          <PageHeaderContent>
            <PageHeaderTitle>Join a workspace</PageHeaderTitle>
            <PageHeaderDescription>Someone invited you to their Murmur workspace.</PageHeaderDescription>
          </PageHeaderContent>
        </PageHeaderRow>
      </PageHeader>
      <Suspense>
        <Accept params={params} />
      </Suspense>
    </main>
  );
}

async function Accept({params}: {params: Promise<{token: string}>}) {
  const me = await currentUser();
  return <AcceptForm params={params} email={me.email} />;
}
