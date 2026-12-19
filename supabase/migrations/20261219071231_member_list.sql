-- T-009: the members page needs each member's email, which lives in auth.users (not readable by
-- clients). Members of a workspace may see who else is in it; nobody else sees anything.
create function public.workspace_people(ws uuid)
returns table (user_id uuid, email text, role text, joined_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select m.user_id, u.email::text, m.role, m.created_at
  from public.workspace_members m
  join auth.users u on u.id = m.user_id
  where m.workspace_id = ws and public.is_member(ws)
  order by m.created_at;
$$;
revoke execute on function public.workspace_people(uuid) from public, anon, authenticated;
grant execute on function public.workspace_people(uuid) to authenticated;
