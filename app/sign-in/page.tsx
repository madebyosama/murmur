import {Suspense} from 'react';
import {PageHeader, PageHeaderContent, PageHeaderDescription, PageHeaderRow, PageHeaderTitle} from '@/components/quartz/ui/page-header';
import {SignInForm} from './sign-in-form';

export default function SignInPage({searchParams}: PageProps<'/sign-in'>) {
  return (
    <main className="mx-auto flex w-full max-w-overlay-sm flex-col gap-6 px-(--gutter-sm) py-20">
      <PageHeader>
        <PageHeaderRow>
          <PageHeaderContent>
            <PageHeaderTitle>Sign in to Murmur</PageHeaderTitle>
            <PageHeaderDescription>New here? Signing in creates your account and your first workspace.</PageHeaderDescription>
          </PageHeaderContent>
        </PageHeaderRow>
      </PageHeader>
      <Suspense>
        <SignInForm searchParams={searchParams as Promise<{next?: string; error?: string}>} />
      </Suspense>
    </main>
  );
}
