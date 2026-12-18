-- T-012: feature flags (REQ-115), changeable without a deploy. See docs/releases.md#feature-flags.
-- A row with workspace_id null is the global value; a row for a workspace overrides it there.
create table public.feature_flags (
  id uuid primary key default gen_random_uuid(),
  key text not null check (key ~ '^[a-z0-9_]+(\.[a-z0-9_]+)*$'),
  workspace_id uuid references public.workspaces (id) on delete cascade,
  enabled boolean not null default false,
  value jsonb, -- e.g. the scoring or prompt version a flag points at
  updated_by uuid, -- the operator who changed it; null when a migration set it
  updated_at timestamptz not null default now()
);
create unique index feature_flags_key on public.feature_flags
  (key, coalesce(workspace_id, '00000000-0000-0000-0000-000000000000'));

alter table public.feature_flags enable row level security;
revoke all on public.feature_flags from anon, authenticated; -- server and jobs read it with the service role

-- Flag changes are operator actions: each one writes an audit row (docs/security.md#audit-log).
create function public.audit_feature_flags() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  f public.feature_flags := case when tg_op = 'DELETE' then old else new end;
begin
  insert into public.audit_log (workspace_id, actor_user_id, action, target_type, target_id, details)
  values (f.workspace_id, coalesce(auth.uid(), f.updated_by),
    case tg_op when 'INSERT' then 'flag.created' when 'UPDATE' then 'flag.changed' else 'flag.deleted' end,
    'flag', f.id, jsonb_build_object('key', f.key, 'enabled', f.enabled, 'value', f.value));
  return null;
end;
$$;
revoke execute on function public.audit_feature_flags() from public, anon, authenticated;
create trigger audit_feature_flags after insert or update or delete on public.feature_flags
  for each row execute function public.audit_feature_flags();
