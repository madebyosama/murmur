-- TST-197 (database part) and the tenancy RLS basics. Runs on the seeded local stack:
-- `npm run test:db`. Everything happens in one transaction that is rolled back.
-- "Sign in as X" = set role authenticated + a JWT whose sub is X (what auth.uid() reads).
begin;
create extension if not exists pgtap with schema extensions;
select plan(31);

select set_config('t.a', (select id::text from public.workspaces where name = 'Workspace A'), true);
select set_config('t.b', (select id::text from public.workspaces where name = 'Workspace B'), true);

-- REQ-002: signing up creates a workspace of one, with the user as owner.
insert into auth.users (id, email) values ('00000000-0000-0000-0000-00000000000d', 'd@test');
select is((select count(*)::int from public.workspaces where created_by = '00000000-0000-0000-0000-00000000000d'),
  1, 'sign-up creates one workspace');
select is((select role from public.workspace_members where user_id = '00000000-0000-0000-0000-00000000000d'),
  'owner', 'sign-up makes the user its owner');
insert into auth.users (id, email) values ('00000000-0000-0000-0000-00000000000e', 'e@test');

-- Signed in as a@test, owner of A.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000a"}', true);
select ok(length(set_config('t.tok', public.invite_member(current_setting('t.a')::uuid, ' E@test '), true)) = 64,
  'an owner invites by email and gets a 64-character token');
select is((select count(*)::int from public.workspace_invites where workspace_id = current_setting('t.a')::uuid),
  1, 'an owner sees the invite');
select is((select count(*)::int from public.workspaces where id = current_setting('t.b')::uuid),
  0, 'a@test cannot see workspace B');
select lives_ok($$update public.workspaces set name = 'Taken' where id = current_setting('t.b')::uuid$$,
  'updating workspace B runs but changes nothing (checked below)');
select throws_ok($$update public.workspaces set is_system = true where id = current_setting('t.a')::uuid$$,
  '42501', null, 'an owner cannot change anything but the name');
select throws_ok($$select public.remove_member(current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000a')$$,
  'P0001', 'A workspace needs at least one owner', 'the last owner cannot leave');
select throws_ok($$select public.set_member_role(current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000a', 'member')$$,
  'P0001', 'A workspace needs at least one owner', 'the last owner cannot become a member');
select throws_ok($$select public.set_member_role(current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000c', 'admin')$$,
  '22023', 'Role must be owner or member', 'roles are owner or member only');

reset role;
select is((select name from public.workspaces where id = current_setting('t.b')::uuid), 'Workspace B',
  'workspace B kept its name');
select isnt(encode((select token_hash from public.workspace_invites where email = 'e@test'), 'hex'),
  current_setting('t.tok'), 'the token itself is not stored');
select is((select email from public.workspace_invites where token_hash = sha256(convert_to(current_setting('t.tok'), 'UTF8'))),
  'e@test', 'the stored hash matches the token, email trimmed and lower-cased');

-- Signed in as c@test, a member (not owner) of A.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000c"}', true);
select throws_ok($$select public.invite_member(current_setting('t.a')::uuid, 'x@test')$$,
  '42501', 'Only an owner can invite', 'a member cannot invite');
select is((select count(*)::int from public.workspace_invites), 0, 'a member cannot see invites');
select lives_ok($$update public.workspaces set name = 'Renamed' where id = current_setting('t.a')::uuid$$,
  'a member renaming runs but changes nothing (checked below)');
select throws_ok($$select public.remove_member(current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000a')$$,
  '42501', 'Only an owner can remove other members', 'a member cannot remove others');

-- Signed in as b@test: the invite is for someone else.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b"}', true);
select throws_ok($$select public.accept_invite(current_setting('t.tok'))$$,
  '42501', 'This invite is for e@test', 'the wrong email is refused and told whose invite it is');

-- Signed in as e@test, the invitee.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000e"}', true);
select is(public.accept_invite(current_setting('t.tok')), current_setting('t.a')::uuid, 'the invitee accepts');
select is((select count(*)::int from public.workspaces where id = current_setting('t.a')::uuid), 1,
  'after accepting, the new member sees workspace A');
select throws_ok($$select public.accept_invite(current_setting('t.tok'))$$,
  'P0001', 'This invite has already been used', 'an invite works once');
select throws_ok($$select public.accept_invite('not-a-token')$$,
  'P0002', 'This invite link is not valid', 'a made-up token is refused');

reset role;
insert into public.workspace_invites (workspace_id, email, role, token_hash, expires_at)
values (current_setting('t.a')::uuid, 'e@test', 'member', sha256(convert_to('old', 'UTF8')), now() - interval '1 minute');
set local role authenticated;
select throws_ok($$select public.accept_invite('old')$$,
  'P0001', 'This invite has expired; ask for a new one', 'an expired invite is refused');

-- Back to a@test: remove e, promote c, then a can step down.
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000a"}', true);
select lives_ok($$select public.remove_member(current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000e')$$,
  'an owner removes a member');
select lives_ok($$select public.set_member_role(current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000c', 'owner')$$,
  'an owner promotes a member');
select lives_ok($$select public.set_member_role(current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000a', 'member')$$,
  'with two owners, one can step down');

select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000e"}', true);
select is((select count(*)::int from public.workspaces where id = current_setting('t.a')::uuid), 0,
  'a removed member loses access at once');

-- Signed out (anon) gets nothing at all.
reset role;
set local role anon;
select throws_ok($$select * from public.workspaces$$, '42501', null, 'anon cannot read workspaces');
select throws_ok($$select public.invite_member(current_setting('t.a')::uuid, 'x@test')$$,
  '42501', null, 'anon cannot call the invite function');

-- Rate limit: 20 invites per workspace per day.
reset role;
select is((select name from public.workspaces where id = current_setting('t.a')::uuid), 'Workspace A',
  'a member could not rename workspace A');
insert into public.workspace_invites (workspace_id, email, role, token_hash)
select current_setting('t.b')::uuid, 'p' || n || '@test', 'member', sha256(convert_to('p' || n, 'UTF8'))
from generate_series(1, 20) n;
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-0000-0000-00000000000b"}', true);
select throws_ok($$select public.invite_member(current_setting('t.b')::uuid, 'q@test')$$,
  'P0001', 'This workspace has sent 20 invites today; try again tomorrow', 'the 21st invite in a day is refused');

select * from finish();
rollback;
