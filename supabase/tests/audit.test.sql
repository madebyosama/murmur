-- REQ-114: each membership action writes one audit_log row, with who did it; the log is append-only.
begin;
create extension if not exists pgtap with schema extensions;
select plan(9);

select set_config('t.a', (select id::text from public.workspaces where name = 'Workspace A'), true);
create function pg_temp.as_user(who text) returns void language sql as $$
  select set_config('role', 'authenticated', true), set_config('request.jwt.claims', json_build_object('sub', who)::text, true);
$$;
create function pg_temp.last_action() returns text language sql as $$
  select action || ' by ' || coalesce(actor_user_id::text, 'nobody') from public.audit_log order by at desc, id limit 1;
$$;
-- now() is fixed inside one transaction; give each action its own time so "last" is well defined.
create function pg_temp.tick() returns void language sql as $$
  update public.audit_log set at = at - interval '1 second';
$$;

select pg_temp.tick();
select pg_temp.as_user('00000000-0000-0000-0000-00000000000a');
select public.invite_member(current_setting('t.a')::uuid, 'b@test');
reset role;
select is(pg_temp.last_action(), 'member.invited by 00000000-0000-0000-0000-00000000000a', 'invite is logged with the owner as actor');
select is((select details->>'email' from public.audit_log where action = 'member.invited'), 'b@test', 'the invite row names the email');

select pg_temp.tick();
select pg_temp.as_user('00000000-0000-0000-0000-00000000000a');
select public.set_member_role(current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000c', 'owner');
reset role;
select is(pg_temp.last_action(), 'member.role_changed by 00000000-0000-0000-0000-00000000000a', 'role change is logged');

select pg_temp.tick();
select pg_temp.as_user('00000000-0000-0000-0000-00000000000a');
select public.remove_member(current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000c');
reset role;
select is(pg_temp.last_action(), 'member.removed by 00000000-0000-0000-0000-00000000000a', 'removal by an owner is logged');

select pg_temp.tick();
insert into public.workspace_members (workspace_id, user_id, role) values (current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000c', 'member');
select pg_temp.tick();
select pg_temp.as_user('00000000-0000-0000-0000-00000000000c');
select public.remove_member(current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000c');
reset role;
select is(pg_temp.last_action(), 'member.left by 00000000-0000-0000-0000-00000000000c', 'leaving is logged as left');

-- A flag change by an operator is logged with the operator as actor.
select pg_temp.tick();
select set_config('request.jwt.claims', '', true); -- an operator writes as the service role, with no signed-in user
insert into public.feature_flags (key, enabled, updated_by) values ('audit.test', true, '00000000-0000-0000-0000-00000000000b');
select is(pg_temp.last_action(), 'flag.created by 00000000-0000-0000-0000-00000000000b', 'a flag change is logged');

-- Append-only, even for the service role that jobs use.
set local role service_role;
select throws_ok($$update public.audit_log set action = 'x'$$, '42501', null, 'service role cannot change audit rows');
select throws_ok($$delete from public.audit_log$$, '42501', null, 'service role cannot delete audit rows');
reset role;
-- A member (not owner) of A sees none of A's audit log.
insert into public.workspace_members (workspace_id, user_id, role) values (current_setting('t.a')::uuid, '00000000-0000-0000-0000-00000000000c', 'member');
select pg_temp.as_user('00000000-0000-0000-0000-00000000000c');
select is((select count(*)::int from public.audit_log where workspace_id = current_setting('t.a')::uuid), 0, 'a plain member cannot read A''s audit log');
reset role;

select * from finish();
rollback;
