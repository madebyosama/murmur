-- TST-010 (R1, NFR-001): nobody reaches another workspace's rows, in any table.
-- As a@test (owner of A, not of B) and as a signed-out visitor, every table is tried with
-- select, insert, update and delete aimed at workspace B. All must touch zero rows.
-- The meta-tests fail when a table in `public` is missing from rls_tables below or has RLS off:
-- a new table must be added here, with its workspace column and an update that would change it.
-- A system table (no workspace column, ws_col null) must show signed-in users and visitors no rows at all.
begin;
create extension if not exists pgtap with schema extensions;
select plan(62);

create temp table rls_tables (tbl text primary key, ws_col text, change text not null);
insert into rls_tables values
  ('workspaces', 'id', 'name = name || ''!'''),
  ('workspace_members', 'workspace_id', 'role = case role when ''owner'' then ''member'' else ''owner'' end'),
  ('workspace_invites', 'workspace_id', 'email = ''x'' || email'),
  ('audit_log', 'workspace_id', 'action = ''x'''),
  ('job_runs', null, 'status = ''ok'''),
  ('feature_flags', null, 'enabled = not enabled');

select set_config('t.a', (select id::text from public.workspaces where name = 'Workspace A'), true);
select set_config('t.b', (select id::text from public.workspaces where name = 'Workspace B'), true);
-- Every table needs rows in A and B, or "zero rows touched" proves nothing.
insert into public.workspace_invites (workspace_id, email, role, token_hash)
values (current_setting('t.a')::uuid, 'pa@test', 'member', sha256('pa')),
       (current_setting('t.b')::uuid, 'pb@test', 'member', sha256('pb'));
insert into public.job_runs (job, correlation_id) values ('rls-test', gen_random_uuid());
insert into public.feature_flags (key, enabled) values ('rls.test', true);
-- B's rows in a table: those of workspace B, or every row of a system table.
create function pg_temp.b_rows(ws_col text) returns text language sql as $$
  select case when ws_col is null then 'true' else format('%I = %L', ws_col, current_setting('t.b')) end;
$$;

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
from rls_tables where ws_col is not null order by tbl;

-- 48 checks: 6 tables x 2 people x select, insert, update, delete against workspace B.
select ok(pg_temp.act(who, format(op, tbl, pg_temp.b_rows(ws_col), change)) <= 0,
  format('%s cannot %s workspace B rows in %s', label, verb, tbl))
from rls_tables
cross join (values ('00000000-0000-0000-0000-00000000000a', 'a@test'), (null, 'signed-out')) as people (who, label)
cross join (values
  ('read', 'select 1 from public.%1$I where %2$s'),
  ('add', 'insert into public.%1$I default values'),
  ('change', 'update public.%1$I set %3$s where %2$s'),
  ('delete', 'delete from public.%1$I where %2$s')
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

select is(pg_temp.act('00000000-0000-0000-0000-00000000000a',
  format('select * from public.workspace_people(%L)', current_setting('t.b'))), 0::bigint,
  'a@test cannot list B''s people');
select is(pg_temp.act(null,
  format('select * from public.workspace_people(%L)', current_setting('t.a'))), -1::bigint,
  'signed-out cannot list anyone');
select is(pg_temp.act('00000000-0000-0000-0000-00000000000a',
  format('select * from public.workspace_people(%L)', current_setting('t.a'))), 2::bigint,
  'a@test lists A''s two people (control)');

-- And B is untouched after all of it.
select is((select count(*)::int from public.workspace_members where workspace_id = current_setting('t.b')::uuid
  and user_id = '00000000-0000-0000-0000-00000000000b' and role = 'owner'), 1, 'b@test is still the owner of B');

select * from finish();
rollback;
