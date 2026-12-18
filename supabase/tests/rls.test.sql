-- TST-010 (R1, NFR-001): nobody reaches another workspace's rows, in any table.
-- As a@test (owner of A, not of B) and as a signed-out visitor, every table is tried with
-- select, insert, update and delete aimed at workspace B. All must touch zero rows.
-- The meta-tests fail when a table in `public` is missing from rls_tables below or has RLS off:
-- a new table must be added here, with its workspace column and an update that would change it.
begin;
create extension if not exists pgtap with schema extensions;
select plan(34);

create temp table rls_tables (tbl text primary key, ws_col text not null, change text not null);
insert into rls_tables values
  ('workspaces', 'id', 'name = name || ''!'''),
  ('workspace_members', 'workspace_id', 'role = case role when ''owner'' then ''member'' else ''owner'' end'),
  ('workspace_invites', 'workspace_id', 'email = ''x'' || email');

select set_config('t.a', (select id::text from public.workspaces where name = 'Workspace A'), true);
select set_config('t.b', (select id::text from public.workspaces where name = 'Workspace B'), true);
-- Every table needs rows in A and B, or "zero rows touched" proves nothing.
insert into public.workspace_invites (workspace_id, email, role, token_hash)
values (current_setting('t.a')::uuid, 'pa@test', 'member', sha256('pa')),
       (current_setting('t.b')::uuid, 'pb@test', 'member', sha256('pb'));

-- Runs one statement as a user (a uuid) or signed out (null). Returns the rows it touched,
-- or -1 when Postgres refused it (permission denied or an RLS check).
create function pg_temp.act(who text, stmt text) returns bigint language plpgsql as $$
declare
  n bigint;
begin
  perform set_config('role', case when who is null then 'anon' else 'authenticated' end, true);
  perform set_config('request.jwt.claims', coalesce(json_build_object('sub', who)::text, ''), true);
  begin
    execute stmt;
    get diagnostics n = row_count;
  exception when insufficient_privilege then
    n := -1;
  end;
  perform set_config('role', 'postgres', true);
  return n;
end;
$$;

-- The meta-tests.
select set_eq($$select tablename::text from pg_tables where schemaname = 'public'$$,
  $$select tbl from rls_tables$$, 'every table in public is in the RLS suite');
select is_empty($$select tablename from pg_tables where schemaname = 'public' and not rowsecurity$$,
  'every table in public has RLS on');

-- Control: a@test does see A's rows, so the zeros below come from RLS, not a broken harness.
select ok(pg_temp.act('00000000-0000-0000-0000-00000000000a',
    format('select 1 from public.%I where %I = %L', tbl, ws_col, current_setting('t.a'))) > 0,
  format('a@test sees its own rows in %s', tbl))
from rls_tables order by tbl;

-- 24 checks: 3 tables x 2 people x select, insert, update, delete against workspace B.
select ok(pg_temp.act(who, format(op, tbl, ws_col, current_setting('t.b'), change)) <= 0,
  format('%s cannot %s workspace B rows in %s', label, verb, tbl))
from rls_tables
cross join (values ('00000000-0000-0000-0000-00000000000a', 'a@test'), (null, 'signed-out')) as people (who, label)
cross join (values
  ('read', 'select 1 from public.%1$I where %2$I = %3$L'),
  ('add', 'insert into public.%1$I (%2$I) values (%3$L)'),
  ('change', 'update public.%1$I set %4$s where %2$I = %3$L'),
  ('delete', 'delete from public.%1$I where %2$I = %3$L')
) as ops (verb, op)
order by tbl, label, verb;

-- Functions called with B's IDs by a@test are refused (-1) or find nothing (0).
select is(pg_temp.act('00000000-0000-0000-0000-00000000000a',
  format('select public.invite_member(%L, %L)', current_setting('t.b'), 'z@test')), -1::bigint,
  'a@test cannot invite into B');
select is(pg_temp.act('00000000-0000-0000-0000-00000000000a',
  format('select public.remove_member(%L, %L)', current_setting('t.b'), '00000000-0000-0000-0000-00000000000b')), -1::bigint,
  'a@test cannot remove B''s owner');
select is(pg_temp.act('00000000-0000-0000-0000-00000000000a',
  format('select public.set_member_role(%L, %L, %L)', current_setting('t.b'), '00000000-0000-0000-0000-00000000000b', 'member')), -1::bigint,
  'a@test cannot change roles in B');
select is(pg_temp.act('00000000-0000-0000-0000-00000000000a',
  format('select 1 where public.is_member(%L)', current_setting('t.b'))), 0::bigint,
  'is_member says a@test is not in B');

-- And B is untouched after all of it.
select is((select count(*)::int from public.workspace_members where workspace_id = current_setting('t.b')::uuid
  and user_id = '00000000-0000-0000-0000-00000000000b' and role = 'owner'), 1, 'b@test is still the owner of B');

select * from finish();
rollback;
