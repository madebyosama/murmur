-- T-016: the content schema (docs/data-model.md). Topics and their sources (tenant), the global
-- content every Topic shares (raw payloads, posts, engagement, stories), the per-Topic work item
-- (topic_posts) and the per-source breaker (source_state).
-- Minimal for Phase 2: Phase 3 adds scoring and delivery columns when their tasks need them.

-- Topics: what a workspace listens for. Members manage them (delete too: [OPEN] OD-17).
create table public.topics (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  workspace_id uuid not null references public.workspaces on delete cascade,
  kind text not null check (kind in ('brand', 'niche', 'client_hunting')),
  name text not null check (length(trim(name)) between 1 and 100),
  keywords text[] not null default '{}',
  excludes text[] not null default '{}',
  competitors text[] not null default '{}',
  deleted_at timestamptz,
  unique (id, workspace_id) -- lets child rows prove they sit in the topic's workspace
);
create index topics_workspace on public.topics (workspace_id) where deleted_at is null;

-- Which sources a Topic uses, with per-source config (an RSS feed URL) and the collect cursor.
-- The (topic_id, workspace_id) key stops a row naming one workspace and another's topic.
create table public.topic_sources (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  workspace_id uuid not null,
  topic_id uuid not null,
  source text not null check (source in ('hn', 'rss', 'youtube', 'bluesky', 'reddit')),
  config jsonb not null default '{}',
  config_hash text not null generated always as (md5(config::text)) stored,
  enabled boolean not null default true,
  cursor jsonb,
  next_collect_at timestamptz not null default now(),
  etag text,
  last_modified text,
  foreign key (topic_id, workspace_id) references public.topics (id, workspace_id) on delete cascade,
  unique (topic_id, source, config_hash)
);
create index topic_sources_workspace on public.topic_sources (workspace_id);
create index topic_sources_due on public.topic_sources (next_collect_at) where enabled;

-- Exact source responses, kept for replay (REQ-025) for 30 days (OD-15). System only.
create table public.raw_payloads (
  id uuid primary key default gen_random_uuid(),
  fetched_at timestamptz not null default now(),
  source text not null check (source in ('hn', 'rss', 'youtube', 'bluesky', 'reddit')),
  request_key text not null, -- the query and cursor that fetched it
  content_hash text not null,
  payload jsonb not null,
  job_run_id uuid references public.job_runs on delete set null,
  unique (source, request_key, content_hash)
);
create index raw_payloads_fetched_at on public.raw_payloads (fetched_at);

-- Near-duplicate posts shown as one item.
create table public.stories (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  first_post_id uuid, -- references posts, added below
  title text,
  post_count int not null default 1 check (post_count >= 1)
);

-- One row per public source item, shared by every Topic that matches it (ADR-019).
-- The work-item columns (status ... locked_by) are the same in every queue table.
create table public.posts (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  source text not null check (source in ('hn', 'rss', 'youtube', 'bluesky', 'reddit')),
  external_id text not null,
  canonical_url text,
  url_hash text,
  author_handle text,
  title text,
  body text,
  published_at timestamptz,
  language text,
  story_id uuid references public.stories on delete set null,
  raw_payload_id uuid references public.raw_payloads on delete set null, -- payloads expire first
  deleted_at_source timestamptz,
  stage text not null default 'fetched' check (stage in ('fetched', 'normalised', 'deduped')),
  status text not null default 'ready' check (status in ('ready', 'leased', 'done', 'dead')),
  attempts int not null default 0,
  last_error text,
  next_attempt_at timestamptz not null default now(),
  locked_until timestamptz,
  locked_by uuid,
  unique (source, external_id)
);
create index posts_url_hash on public.posts (url_hash);
create index posts_published_at on public.posts (published_at);
create index posts_claim on public.posts (status, next_attempt_at);
alter table public.stories add foreign key (first_post_id) references public.posts on delete set null;

-- Engagement over time, for Reach, Speed and the 24 h re-score. Null = the source doesn't give it.
create table public.post_engagement (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts on delete cascade,
  observed_at timestamptz not null default now(),
  likes bigint,
  comments bigint,
  shares bigint,
  views bigint,
  unique (post_id, observed_at)
);

-- The tenant work item: a post that matched a Topic.
create table public.topic_posts (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  workspace_id uuid not null,
  topic_id uuid not null,
  post_id uuid not null references public.posts on delete cascade,
  stage text not null default 'matched' check (stage in ('matched', 'labelling', 'scored', 'explaining', 'done')),
  status text not null default 'ready' check (status in ('ready', 'leased', 'done', 'dead')),
  attempts int not null default 0,
  last_error text,
  next_attempt_at timestamptz not null default now(),
  locked_until timestamptz,
  locked_by uuid,
  matched_at timestamptz not null default now(),
  published_at timestamptz, -- copied from the post, for inbox order
  foreign key (topic_id, workspace_id) references public.topics (id, workspace_id) on delete cascade,
  unique (topic_id, post_id)
);
create index topic_posts_workspace on public.topic_posts (workspace_id);
create index topic_posts_post on public.topic_posts (post_id); -- the posts RLS check
create index topic_posts_claim on public.topic_posts (status, next_attempt_at);

-- Circuit breaker and rate budget, one row per source. System only.
create table public.source_state (
  source text primary key check (source in ('hn', 'rss', 'youtube', 'bluesky', 'reddit')),
  breaker text not null default 'closed' check (breaker in ('closed', 'open', 'half_open')),
  consecutive_failures int not null default 0,
  opened_at timestamptz,
  next_probe_at timestamptz,
  window_started_at timestamptz,
  requests_in_window int not null default 0,
  last_success_at timestamptz,
  last_error text
);

-- RLS. Supabase grants every table to anon and authenticated by default; start from nothing.
alter table public.topics enable row level security;
alter table public.topic_sources enable row level security;
alter table public.raw_payloads enable row level security;
alter table public.stories enable row level security;
alter table public.posts enable row level security;
alter table public.post_engagement enable row level security;
alter table public.topic_posts enable row level security;
alter table public.source_state enable row level security;
revoke all on public.topics, public.topic_sources, public.raw_payloads, public.stories, public.posts,
  public.post_engagement, public.topic_posts, public.source_state from anon, authenticated;

-- Members manage their workspace's topics and sources; the columns jobs own stay out of reach.
grant select, delete on public.topics, public.topic_sources to authenticated;
grant insert (workspace_id, kind, name, keywords, excludes, competitors) on public.topics to authenticated;
grant update (kind, name, keywords, excludes, competitors, deleted_at) on public.topics to authenticated;
grant insert (workspace_id, topic_id, source, config, enabled) on public.topic_sources to authenticated;
grant update (config, enabled) on public.topic_sources to authenticated;
create policy "members read topics" on public.topics for select to authenticated using (public.is_member(workspace_id));
create policy "members add topics" on public.topics for insert to authenticated with check (public.is_member(workspace_id));
create policy "members change topics" on public.topics for update to authenticated
  using (public.is_member(workspace_id)) with check (public.is_member(workspace_id));
create policy "members delete topics" on public.topics for delete to authenticated using (public.is_member(workspace_id));
create policy "members read sources" on public.topic_sources for select to authenticated using (public.is_member(workspace_id));
create policy "members add sources" on public.topic_sources for insert to authenticated with check (public.is_member(workspace_id));
create policy "members change sources" on public.topic_sources for update to authenticated
  using (public.is_member(workspace_id)) with check (public.is_member(workspace_id));
create policy "members delete sources" on public.topic_sources for delete to authenticated using (public.is_member(workspace_id));

-- Read only, written by jobs. A post (and its engagement and story) is visible to a member of
-- any workspace with a topic post for it. Each check leans on the RLS of the table it reads.
grant select on public.topic_posts, public.posts, public.post_engagement, public.stories to authenticated;
create policy "members read topic posts" on public.topic_posts for select to authenticated
  using (public.is_member(workspace_id));
create policy "members read their posts" on public.posts for select to authenticated
  using (exists (select 1 from public.topic_posts tp where tp.post_id = posts.id));
create policy "members read their posts' engagement" on public.post_engagement for select to authenticated
  using (exists (select 1 from public.posts p where p.id = post_engagement.post_id));
create policy "members read their posts' stories" on public.stories for select to authenticated
  using (exists (select 1 from public.posts p where p.story_id = stories.id));
-- raw_payloads and source_state: no client access at all (the user-facing source status comes
-- from a function in T-024).
