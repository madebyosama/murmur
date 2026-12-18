-- T-007: tenancy. Workspaces, their members and invites; is_member() for every RLS policy;
-- a sign-up trigger (REQ-002) and owner-checked RPCs for invites, removal and roles (REQ-003).
-- Clients never write these tables directly: every write goes through a function below.

create table public.workspaces (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  name text not null check (length(trim(name)) between 1 and 100),
  created_by uuid references auth.users on delete set null,
  is_system boolean not null default false -- the canary workspace (T-025)
);

create table public.workspace_members (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  workspace_id uuid not null references public.workspaces on delete cascade,
  user_id uuid not null references auth.users on delete cascade,
  role text not null check (role in ('owner', 'member')),
  unique (workspace_id, user_id)
);
create index workspace_members_user_id on public.workspace_members (user_id);

create table public.workspace_invites (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  workspace_id uuid not null references public.workspaces on delete cascade,
  email text not null check (email = lower(trim(email)) and email like '_%@_%'),
  role text not null check (role in ('owner', 'member')),
  token_hash bytea not null unique, -- sha256 of the token; the token itself is never stored
  invited_by uuid references auth.users on delete set null,
  expires_at timestamptz not null default now() + interval '7 days',
  accepted_at timestamptz,
  accepted_by uuid references auth.users on delete set null
);
create unique index workspace_invites_pending on public.workspace_invites (workspace_id, email)
  where accepted_at is null;

-- RLS: is the signed-in user a member (or, with 'owner', an owner) of this workspace?
-- security definer so policies on workspace_members can call it without recursing.
create function public.is_member(ws uuid, min_role text default 'member') returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.workspace_members m
    where m.workspace_id = ws and m.user_id = auth.uid()
      and (min_role = 'member' or (min_role = 'owner' and m.role = 'owner'))
  );
$$;

alter table public.workspaces enable row level security;
alter table public.workspace_members enable row level security;
alter table public.workspace_invites enable row level security;

create policy "members read their workspaces" on public.workspaces
  for select to authenticated using (public.is_member(id));
create policy "owners rename their workspaces" on public.workspaces
  for update to authenticated using (public.is_member(id, 'owner')) with check (public.is_member(id, 'owner'));
create policy "members read their workspace's members" on public.workspace_members
  for select to authenticated using (public.is_member(workspace_id));
create policy "owners read their workspace's invites" on public.workspace_invites
  for select to authenticated using (public.is_member(workspace_id, 'owner'));

-- Supabase grants every table to anon and authenticated by default; narrow that.
revoke all on public.workspaces, public.workspace_members, public.workspace_invites from anon, authenticated;
grant select on public.workspaces, public.workspace_members, public.workspace_invites to authenticated;
grant update (name) on public.workspaces to authenticated; -- owners may rename, nothing else

-- REQ-002: every new account gets a workspace of one, with the user as owner.
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  ws uuid;
begin
  insert into public.workspaces (name, created_by) values ('My workspace', new.id) returning id into ws;
  insert into public.workspace_members (workspace_id, user_id, role) values (ws, new.id, 'owner');
  return new;
end;
$$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- REQ-003: an owner invites by email. Returns the token once; only its hash is kept.
-- Inviting the same email again replaces the pending invite (new token, new 7 days).
create function public.invite_member(ws uuid, invitee_email text, invitee_role text default 'member')
returns text language plpgsql security definer set search_path = '' as $$
declare
  token text := replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '');
begin
  if not public.is_member(ws, 'owner') then
    raise exception 'Only an owner can invite' using errcode = '42501';
  end if;
  if (select count(*) from public.workspace_invites
      where workspace_id = ws and created_at > now() - interval '1 day') >= 20 then
    raise exception 'This workspace has sent 20 invites today; try again tomorrow' using errcode = 'P0001';
  end if;
  insert into public.workspace_invites (workspace_id, email, role, token_hash, invited_by)
  values (ws, lower(trim(invitee_email)), invitee_role, sha256(convert_to(token, 'UTF8')), auth.uid())
  on conflict (workspace_id, email) where accepted_at is null do update
    set role = excluded.role, token_hash = excluded.token_hash, invited_by = excluded.invited_by,
        created_at = now(), expires_at = now() + interval '7 days';
  return token;
end;
$$;

-- The signed-in user accepts an invite sent to their own email. Single use; expires after 7 days.
create function public.accept_invite(invite_token text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  inv public.workspace_invites;
  my_email text := (select lower(email) from auth.users where id = auth.uid());
begin
  if auth.uid() is null then
    raise exception 'Sign in to accept an invite' using errcode = '42501';
  end if;
  select * into inv from public.workspace_invites
    where token_hash = sha256(convert_to(invite_token, 'UTF8')) for update;
  if not found then
    raise exception 'This invite link is not valid' using errcode = 'P0002';
  elsif inv.accepted_at is not null then
    raise exception 'This invite has already been used' using errcode = 'P0001';
  elsif inv.expires_at < now() then
    raise exception 'This invite has expired; ask for a new one' using errcode = 'P0001';
  elsif inv.email <> my_email then
    raise exception 'This invite is for %', inv.email using errcode = '42501';
  end if;
  insert into public.workspace_members (workspace_id, user_id, role)
    values (inv.workspace_id, auth.uid(), inv.role)
    on conflict (workspace_id, user_id) do nothing;
  update public.workspace_invites set accepted_at = now(), accepted_by = auth.uid() where id = inv.id;
  return inv.workspace_id;
end;
$$;

-- An owner removes a member, or a member leaves. The last owner can't go.
create function public.remove_member(ws uuid, target uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  target_role text;
begin
  if not (public.is_member(ws, 'owner') or (target = auth.uid() and public.is_member(ws))) then
    raise exception 'Only an owner can remove other members' using errcode = '42501';
  end if;
  perform 1 from public.workspace_members where workspace_id = ws for update; -- no two owners leave at once
  select role into target_role from public.workspace_members where workspace_id = ws and user_id = target;
  if target_role is null then
    raise exception 'Not a member of this workspace' using errcode = 'P0002';
  elsif target_role = 'owner'
    and (select count(*) from public.workspace_members where workspace_id = ws and role = 'owner') = 1 then
    raise exception 'A workspace needs at least one owner' using errcode = 'P0001';
  end if;
  delete from public.workspace_members where workspace_id = ws and user_id = target;
end;
$$;

-- An owner changes a member's role. The last owner can't become a member.
create function public.set_member_role(ws uuid, target uuid, new_role text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  target_role text;
begin
  if not public.is_member(ws, 'owner') then
    raise exception 'Only an owner can change roles' using errcode = '42501';
  elsif new_role not in ('owner', 'member') then
    raise exception 'Role must be owner or member' using errcode = '22023';
  end if;
  perform 1 from public.workspace_members where workspace_id = ws for update;
  select role into target_role from public.workspace_members where workspace_id = ws and user_id = target;
  if target_role is null then
    raise exception 'Not a member of this workspace' using errcode = 'P0002';
  elsif target_role = 'owner' and new_role = 'member'
    and (select count(*) from public.workspace_members where workspace_id = ws and role = 'owner') = 1 then
    raise exception 'A workspace needs at least one owner' using errcode = 'P0001';
  end if;
  update public.workspace_members set role = new_role where workspace_id = ws and user_id = target;
end;
$$;

-- Functions are executable by PUBLIC by default; only signed-in users may call these.
revoke execute on function public.is_member(uuid, text), public.handle_new_user(),
  public.invite_member(uuid, text, text), public.accept_invite(text),
  public.remove_member(uuid, uuid), public.set_member_role(uuid, uuid, text)
  from public, anon, authenticated;
grant execute on function public.is_member(uuid, text), public.invite_member(uuid, text, text),
  public.accept_invite(text), public.remove_member(uuid, uuid), public.set_member_role(uuid, uuid, text)
  to authenticated;
