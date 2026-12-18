-- Quick Game Sports schema v0.1.0
-- Run in Supabase SQL Editor.
-- Public app access is read-only. Only trusted server-side jobs should write.

create extension if not exists pgcrypto;

create table if not exists public.sports (
  sport_code text primary key check (sport_code in ('NFL','CFB','CBB','NBA','MLB')),
  display_name text not null,
  enabled boolean not null default false,
  created_at timestamptz not null default now()
);

insert into public.sports (sport_code, display_name, enabled) values
  ('NFL','NFL',true),
  ('CFB','College Football',true),
  ('CBB','Men''s College Basketball',true),
  ('NBA','NBA',false),
  ('MLB','MLB',false)
on conflict (sport_code) do update
set display_name = excluded.display_name;

create table if not exists public.teams (
  id uuid primary key default gen_random_uuid(),
  sport_code text not null references public.sports(sport_code),
  source_name text not null,
  source_team_id text,
  source_team_name text not null,
  display_name text not null,
  abbreviation text,
  conference_name text,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (sport_code, source_name, source_team_id),
  unique (sport_code, source_name, source_team_name)
);

create table if not exists public.players (
  id uuid primary key default gen_random_uuid(),
  sport_code text not null references public.sports(sport_code),
  source_name text not null,
  source_player_id text,
  source_player_name text not null,
  display_name text not null,
  position text,
  team_id uuid references public.teams(id),
  active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (sport_code, source_name, source_player_id)
);

create table if not exists public.games (
  id uuid primary key default gen_random_uuid(),
  sport_code text not null references public.sports(sport_code),
  source_name text not null,
  source_game_id text not null,
  source_game_key text not null unique,
  season integer not null,
  season_type text not null default 'regular',
  game_date date not null,
  game_start timestamptz,
  home_team_id uuid references public.teams(id),
  away_team_id uuid references public.teams(id),
  home_team_source_name text,
  away_team_source_name text,
  home_record text,
  away_record text,
  status text not null default 'scheduled',
  home_score integer,
  away_score integer,
  venue text,
  last_source_update timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (home_team_id is null or away_team_id is null or home_team_id <> away_team_id)
);

create index if not exists games_date_sport_idx
  on public.games (game_date, sport_code, game_start);

create table if not exists public.data_sources (
  id uuid primary key default gen_random_uuid(),
  source_name text not null unique,
  source_url text,
  license_name text,
  license_url text,
  attribution_text text,
  commercial_use_reviewed boolean not null default false,
  notes text,
  updated_at timestamptz not null default now()
);

create table if not exists public.stat_definitions (
  id uuid primary key default gen_random_uuid(),
  sport_code text not null references public.sports(sport_code),
  stat_code text not null,
  display_name text not null,
  entity_type text not null check (entity_type in ('team','player')),
  category text not null,
  higher_is_better boolean not null,
  eligible_for_matchup boolean not null default false,
  description text,
  unit text,
  minimum_sample numeric,
  source_name text,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (sport_code, stat_code)
);

create table if not exists public.team_stat_snapshots (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.teams(id),
  sport_code text not null references public.sports(sport_code),
  season integer not null,
  season_type text not null default 'regular',
  stat_definition_id uuid not null references public.stat_definitions(id),
  stat_value numeric not null,
  rank integer,
  percentile numeric,
  sample_size numeric,
  source_name text not null,
  retrieved_at timestamptz not null default now(),
  unique (team_id, season, season_type, stat_definition_id, source_name)
);

create index if not exists team_stats_lookup_idx
  on public.team_stat_snapshots (sport_code, season, stat_definition_id);

create table if not exists public.player_stat_snapshots (
  id uuid primary key default gen_random_uuid(),
  player_id uuid not null references public.players(id),
  team_id uuid references public.teams(id),
  sport_code text not null references public.sports(sport_code),
  season integer not null,
  stat_definition_id uuid not null references public.stat_definitions(id),
  stat_value numeric not null,
  rank integer,
  percentile numeric,
  sample_size numeric,
  source_name text not null,
  retrieved_at timestamptz not null default now(),
  unique (player_id, season, stat_definition_id, source_name)
);

create table if not exists public.matchup_insights (
  id uuid primary key default gen_random_uuid(),
  game_id uuid not null references public.games(id) on delete cascade,
  insight_rank integer not null check (insight_rank between 1 and 3),
  stat_definition_id uuid not null references public.stat_definitions(id),
  offense_team_id uuid references public.teams(id),
  defense_team_id uuid references public.teams(id),
  offense_value numeric,
  defense_value numeric,
  offense_rank integer,
  defense_rank integer,
  rank_difference integer,
  matchup_score numeric,
  advantage_side text check (advantage_side in ('home','away','neutral')),
  explanation text,
  season integer not null,
  generated_at timestamptz not null default now(),
  unique (game_id, insight_rank)
);

create table if not exists public.player_watch (
  id uuid primary key default gen_random_uuid(),
  game_id uuid not null references public.games(id) on delete cascade,
  team_id uuid not null references public.teams(id),
  player_id uuid not null references public.players(id),
  selection_rank integer not null check (selection_rank between 1 and 2),
  primary_stat_definition_id uuid references public.stat_definitions(id),
  primary_stat_value numeric,
  season integer not null,
  explanation text,
  generated_at timestamptz not null default now(),
  unique (game_id, team_id, selection_rank),
  unique (game_id, player_id)
);

create table if not exists public.explainers (
  id uuid primary key default gen_random_uuid(),
  sport_code text references public.sports(sport_code),
  title text not null,
  short_description text,
  body_markdown text not null,
  example_markdown text,
  stat_code text,
  published boolean not null default false,
  publish_date date,
  created_at timestamptz not null default now()
);

create table if not exists public.leaderboards (
  id uuid primary key default gen_random_uuid(),
  sport_code text not null references public.sports(sport_code),
  season integer not null,
  stat_definition_id uuid not null references public.stat_definitions(id),
  entity_type text not null check (entity_type in ('team','player')),
  entity_id uuid not null,
  leaderboard_rank integer not null,
  stat_value numeric not null,
  generated_at timestamptz not null default now(),
  unique (sport_code, season, stat_definition_id, entity_type, leaderboard_rank)
);

create table if not exists public.feed_items (
  id uuid primary key default gen_random_uuid(),
  sport_code text references public.sports(sport_code),
  feed_date date not null,
  position integer not null,
  card_type text not null check (
    card_type in ('matchup','player_leaderboard','team_leaderboard',
                  'stat_explainer','injury_update','sponsored','advertisement')
  ),
  content_id uuid,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (feed_date, position, sport_code)
);

create index if not exists feed_items_date_idx
  on public.feed_items (feed_date, active, position);

create table if not exists public.pipeline_runs (
  id uuid primary key default gen_random_uuid(),
  sport_code text references public.sports(sport_code),
  pipeline_name text not null,
  status text not null check (status in ('running','success','failed')),
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  rows_processed integer,
  error_message text,
  metadata jsonb not null default '{}'::jsonb
);

-- Enable RLS on all application tables.
do $$
declare
  t text;
begin
  foreach t in array array[
    'sports','teams','players','games','data_sources','stat_definitions',
    'team_stat_snapshots','player_stat_snapshots','matchup_insights',
    'player_watch','explainers','leaderboards','feed_items','pipeline_runs'
  ]
  loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- Guest users can read published app data. No public write policies are created.
-- Pipeline writes use the server-side secret key and must never be embedded in the app.
do $$
declare
  t text;
begin
  foreach t in array array[
    'sports','teams','players','games','data_sources','stat_definitions',
    'team_stat_snapshots','player_stat_snapshots','matchup_insights',
    'player_watch','explainers','leaderboards','feed_items'
  ]
  loop
    execute format(
      'drop policy if exists "guest read access" on public.%I', t
    );
    execute format(
      'create policy "guest read access" on public.%I for select to anon, authenticated using (true)', t
    );
  end loop;
end $$;

-- Operational pipeline logs remain private to server-side credentials.
revoke all on public.pipeline_runs from anon, authenticated;

-- Seed initial metric definitions; validate source availability and definitions
-- before using these metrics in production calculations.
insert into public.stat_definitions
  (sport_code, stat_code, display_name, entity_type, category,
   higher_is_better, eligible_for_matchup, description, minimum_sample, source_name)
values
  ('NFL','pass_epa_per_play','Pass EPA/play','team','offense',true,true,
   'Expected points added per pass play',100,'nflverse'),
  ('NFL','pass_success_rate','Pass success rate','team','offense',true,true,
   'Share of pass plays considered successful',100,'nflverse'),
  ('NFL','rush_epa_per_play','Rush EPA/play','team','offense',true,true,
   'Expected points added per rush play',75,'nflverse'),
  ('NFL','rush_success_rate','Rush success rate','team','offense',true,true,
   'Share of rush plays considered successful',75,'nflverse'),
  ('CFB','pass_epa_per_play','Pass EPA/play','team','offense',true,true,
   'Expected points added per pass play',100,'CollegeFootballData.com'),
  ('CFB','pass_success_rate','Pass success rate','team','offense',true,true,
   'Share of pass plays considered successful',100,'CollegeFootballData.com'),
  ('CFB','rush_epa_per_play','Rush EPA/play','team','offense',true,true,
   'Expected points added per rush play',75,'CollegeFootballData.com'),
  ('CFB','rush_success_rate','Rush success rate','team','offense',true,true,
   'Share of rush plays considered successful',75,'CollegeFootballData.com'),
  ('CBB','adj_off_eff','Adjusted Offensive Efficiency','team','offense',true,true,
   'Points scored per 100 possessions adjusted for opponent strength',10,'CollegeBasketballData.com'),
  ('CBB','adj_def_eff','Adjusted Defensive Efficiency','team','defense',false,true,
   'Points allowed per 100 possessions adjusted for opponent strength',10,'CollegeBasketballData.com'),
  ('CBB','efg_pct','Effective Field Goal Percentage','team','offense',true,true,
   'Field goal percentage adjusted for three-point value',100,'CollegeBasketballData.com'),
  ('CBB','turnover_rate','Turnover Rate','team','offense',false,true,
   'Share of possessions ending in a turnover',100,'CollegeBasketballData.com'),
  ('CBB','off_rebound_rate','Offensive Rebound Rate','team','offense',true,true,
   'Share of available offensive rebounds secured',50,'CollegeBasketballData.com'),
  ('CBB','ft_rate','Free Throw Rate','team','offense',true,true,
   'Free throw attempts relative to field goal attempts',50,'CollegeBasketballData.com')
on conflict (sport_code, stat_code) do nothing;

insert into public.data_sources
  (source_name, source_url, license_name, license_url, attribution_text,
   commercial_use_reviewed, notes)
values
  ('nflverse','https://github.com/nflverse/nflverse-data','CC BY 4.0 (dataset-dependent)',
   'https://github.com/nflverse/nflverse-data/blob/main/LICENSE.md',
   'Data provided by nflverse.',false,
   'Most datasets CC BY 4.0; FTN and any individually marked datasets require separate review.'),
  ('CollegeFootballData.com','https://collegefootballdata.com/','Rad Sports Analytics API Terms',
   'https://collegefootballdata.com/terms','Data provided by CollegeFootballData.com.',
   true,'Commercial application use permitted subject to terms, shared quotas, and redistribution restrictions.'),
  ('CollegeBasketballData.com','https://collegebasketballdata.com/','Rad Sports Analytics API Terms',
   'https://www.collegebasketballdata.com/terms','Data provided by CollegeBasketballData.com.',
   true,'Commercial application use permitted subject to terms and shared CFBD/CBBD quotas.')
on conflict (source_name) do nothing;
