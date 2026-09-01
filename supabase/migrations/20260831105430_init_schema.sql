-- Core schema for the paint-by-numbers platform.
--
-- paintings   -- source artworks pulled from the SMK (Statens Museum for Kunst) API
-- puzzles     -- generated paint-by-numbers puzzles derived from a painting
-- rotation_schedule -- which puzzle is "the current one" for end users, and when

create extension if not exists pgcrypto;

create table public.paintings (
    id uuid primary key default gen_random_uuid(),
    smk_object_number text not null unique,
    title text not null,
    artist text,
    production_date text,
    source_image_url text not null,
    license text not null default 'public_domain',
    fetched_at timestamptz not null default now()
);

comment on table public.paintings is 'Artworks pulled from the SMK open API. smk_object_number is the external key used to avoid re-pulling/reusing the same painting.';

create table public.puzzles (
    id uuid primary key default gen_random_uuid(),
    painting_id uuid not null references public.paintings (id) on delete cascade,
    settings jsonb not null default '{}'::jsonb,
    palette jsonb not null,
    svg_storage_path text not null,
    reference_png_storage_path text not null,
    status text not null default 'draft' check (status in ('draft', 'published')),
    created_at timestamptz not null default now()
);

comment on table public.puzzles is 'A generated paint-by-numbers puzzle for a painting. settings = generator options used; palette = [{"num": int, "rgb": [r,g,b]}, ...]; *_storage_path are keys into the "puzzles" storage bucket.';

create index puzzles_painting_id_idx on public.puzzles (painting_id);
create index puzzles_status_idx on public.puzzles (status);

create table public.rotation_schedule (
    id uuid primary key default gen_random_uuid(),
    puzzle_id uuid not null references public.puzzles (id) on delete cascade,
    cadence text not null check (cadence in ('daily', 'weekly')),
    active_from timestamptz not null,
    active_until timestamptz not null,
    created_at timestamptz not null default now(),
    constraint rotation_schedule_valid_window check (active_until > active_from)
);

comment on table public.rotation_schedule is 'Controls which puzzle end users currently see. The "active" puzzle is the row where now() falls between active_from and active_until.';

create index rotation_schedule_window_idx on public.rotation_schedule (active_from, active_until);

-- Row Level Security: the generator backend writes via the service_role key (bypasses RLS).
-- The app reads via the anon key and only ever sees published puzzles / their paintings / their schedule.

alter table public.paintings enable row level security;
alter table public.puzzles enable row level security;
alter table public.rotation_schedule enable row level security;

create policy "anon can read paintings behind a published puzzle"
    on public.paintings for select
    to anon, authenticated
    using (
        exists (
            select 1 from public.puzzles p
            where p.painting_id = paintings.id
            and p.status = 'published'
        )
    );

create policy "anon can read published puzzles"
    on public.puzzles for select
    to anon, authenticated
    using (status = 'published');

create policy "anon can read schedule rows for published puzzles"
    on public.rotation_schedule for select
    to anon, authenticated
    using (
        exists (
            select 1 from public.puzzles p
            where p.id = rotation_schedule.puzzle_id
            and p.status = 'published'
        )
    );

-- Since Supabase no longer auto-exposes new public-schema tables to the Data API roles,
-- the base table privileges below are required in addition to the RLS policies above.
grant usage on schema public to anon, authenticated;
grant select on public.paintings, public.puzzles, public.rotation_schedule to anon, authenticated;

-- The generator backend connects as service_role. It bypasses RLS but (as of the
-- current auto_expose_new_tables=false default) still needs explicit base grants.
grant usage on schema public to service_role;
grant select, insert, update, delete on public.paintings, public.puzzles, public.rotation_schedule to service_role;
