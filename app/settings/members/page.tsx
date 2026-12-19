import {Suspense} from 'react';
import {AppShell} from '@/components/murmur/app-shell';
import {PageHeader, PageHeaderContent, PageHeaderDescription, PageHeaderRow, PageHeaderTitle} from '@/components/quartz/ui/page-header';
import {Table, TableBody, TableCell, TableHead, TableHeader, TableRow} from '@/components/quartz/ui/table';
import {workspaces} from '@/lib/server/auth';
import {supabaseServer} from '@/lib/server/supabase';
import {InviteForm, MemberActions} from './members-client';

export default function MembersPage() {
  return (
    <AppShell crumbs={[{label: 'Settings'}, {label: 'Members'}]}>
      <Suspense>
        <Members />
      </Suspense>
    </AppShell>
  );
}

async function Members() {
  const {me, current} = await workspaces();
  const supabase = await supabaseServer();
  const {data: people, error} = await supabase.rpc('workspace_people', {ws: current.id});
  if (error) throw new Error(`Could not load the members: ${error.message}`);
  const iAmOwner = current.role === 'owner';
  const dateFormat = new Intl.DateTimeFormat('en', {dateStyle: 'medium'});

  return (
    <>
      <PageHeader>
        <PageHeaderRow>
          <PageHeaderContent>
            <PageHeaderTitle>Members</PageHeaderTitle>
            <PageHeaderDescription>Everyone in {current.name}. Switch workspace from the menu at the top.</PageHeaderDescription>
          </PageHeaderContent>
        </PageHeaderRow>
      </PageHeader>
      <Table title="People" count={people.length}>
        <TableHeader>
          <TableRow>
            <TableHead>Email</TableHead>
            <TableHead>Role</TableHead>
            <TableHead>Joined</TableHead>
            <TableHead><span className="sr-only">Actions</span></TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {people.map(p => (
            <TableRow key={p.user_id}>
              <TableCell>{p.email}{p.user_id === me.id ? ' (you)' : ''}</TableCell>
              <TableCell>{p.role === 'owner' ? 'Owner' : 'Member'}</TableCell>
              <TableCell>{dateFormat.format(new Date(p.joined_at))}</TableCell>
              <TableCell>
                <MemberActions userId={p.user_id} email={p.email} role={p.role} isMe={p.user_id === me.id} iAmOwner={iAmOwner} />
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
      {iAmOwner && (
        <section className="flex max-w-overlay-sm flex-col gap-4">
          <h2 className="type-heading">Invite someone</h2>
          <InviteForm />
        </section>
      )}
    </>
  );
}
