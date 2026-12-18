-- T-010: run records (job_runs, NFR-015 / R3) and the audit log (REQ-114).

-- One row per job run: the durable record of what every job did (Supabase's own logs are short-lived).
create table public.job_runs (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  job text not null,
  correlation_id uuid not null,
  source text,
  topic_id uuid, -- references topics once they exist (Phase 2)
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  status text not null default 'running' check (status in ('running', 'ok', 'failed')),
  items_in int not null default 0,
  items_out int not null default 0,
  items_failed int not null default 0,
  cost_usd numeric(12, 6) not null default 0,
  error text,
  check ((status = 'running') = (finished_at is null)),
  check (status <> 'failed' or error is not null) -- a failure always says why
);
create index job_runs_job on public.job_runs (job, started_at desc);
create index job_runs_source on public.job_runs (source, started_at desc);

-- Append-only record of account and membership actions. workspace_id is a plain uuid, not a
-- foreign key, so the history outlives a deleted workspace.
create table public.audit_log (
  id uuid primary key default gen_random_uuid(),
  at timestamptz not null default now(),
  workspace_id uuid,
  actor_user_id uuid, -- null when the system acted
  action text not null,
  target_type text not null,
  target_id uuid,
  details jsonb not null default '{}'
);
create index audit_log_workspace on public.audit_log (workspace_id, at desc);

alter table public.job_runs enable row level security;
alter table public.audit_log enable row level security;
create policy "owners read their workspace's audit log" on public.audit_log
  for select to authenticated using (public.is_member(workspace_id, 'owner'));
-- job_runs: no client access at all; jobs use the service role.
revoke all on public.job_runs, public.audit_log from anon, authenticated;
grant select on public.audit_log to authenticated;
revoke update, delete, truncate on public.audit_log from service_role; -- append-only, even for jobs

-- Audit writes come from triggers on the tenancy tables, so every path is covered: the sign-up
-- trigger, the invite and member functions, the seed, and anything added later.
create function public.audit_tenancy() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  actor uuid := auth.uid();
begin
  if tg_table_name = 'workspaces' then
    if tg_op = 'INSERT' then
      insert into public.audit_log (workspace_id, actor_user_id, action, target_type, target_id)
      values (new.id, coalesce(actor, new.created_by), 'workspace.created', 'workspace', new.id);
    elsif tg_op = 'UPDATE' and new.name is distinct from old.name then
      insert into public.audit_log (workspace_id, actor_user_id, action, target_type, target_id, details)
      values (new.id, actor, 'workspace.renamed', 'workspace', new.id, jsonb_build_object('from', old.name, 'to', new.name));
    end if;
  elsif tg_table_name = 'workspace_members' then
    if tg_op = 'INSERT' then
      insert into public.audit_log (workspace_id, actor_user_id, action, target_type, target_id, details)
      values (new.workspace_id, coalesce(actor, new.user_id), 'member.added', 'user', new.user_id, jsonb_build_object('role', new.role));
    elsif tg_op = 'UPDATE' and new.role is distinct from old.role then
      insert into public.audit_log (workspace_id, actor_user_id, action, target_type, target_id, details)
      values (new.workspace_id, actor, 'member.role_changed', 'user', new.user_id, jsonb_build_object('from', old.role, 'to', new.role));
    elsif tg_op = 'DELETE' then
      insert into public.audit_log (workspace_id, actor_user_id, action, target_type, target_id)
      values (old.workspace_id, actor, case when actor = old.user_id then 'member.left' else 'member.removed' end, 'user', old.user_id);
    end if;
  elsif tg_table_name = 'workspace_invites' then
    if new.accepted_at is not null and old.accepted_at is null then
      insert into public.audit_log (workspace_id, actor_user_id, action, target_type, target_id, details)
      values (new.workspace_id, actor, 'invite.accepted', 'invite', new.id, jsonb_build_object('email', new.email));
    elsif tg_op = 'INSERT' or new.token_hash is distinct from old.token_hash then
      insert into public.audit_log (workspace_id, actor_user_id, action, target_type, target_id, details)
      values (new.workspace_id, actor, 'member.invited', 'invite', new.id, jsonb_build_object('email', new.email, 'role', new.role));
    end if;
  end if;
  return null;
end;
$$;
revoke execute on function public.audit_tenancy() from public, anon, authenticated;

create trigger audit_workspaces after insert or update on public.workspaces
  for each row execute function public.audit_tenancy();
create trigger audit_workspace_members after insert or update or delete on public.workspace_members
  for each row execute function public.audit_tenancy();
create trigger audit_workspace_invites after insert or update on public.workspace_invites
  for each row execute function public.audit_tenancy();
