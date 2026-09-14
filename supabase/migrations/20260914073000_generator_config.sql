-- Admin-configurable settings for the generator backend's automated pipeline: how often
-- a new puzzle is prepared, and the default SMK/generation tuning knobs it uses.
-- Singleton table (single row, id fixed to 1) — read/written by the control panel via
-- the service_role key, same as paintings/puzzles/rotation_schedule.

create table public.generator_config (
    id smallint primary key default 1,
    enabled boolean not null default true,
    cadence_days integer not null default 7 check (cadence_days > 0),
    nr_of_colors integer not null default 24 check (nr_of_colors >= 2),
    max_facets integer not null default 400 check (max_facets >= 10),
    min_facet_size integer not null default 20 check (min_facet_size >= 1),
    max_regions_per_color integer not null default 0 check (max_regions_per_color >= 0),
    updated_at timestamptz not null default now(),
    constraint generator_config_singleton check (id = 1)
);

comment on table public.generator_config is 'Singleton row (id=1) controlling the automated puzzle-prep pipeline: cadence_days is how often a new puzzle is scheduled (7 = weekly, 1 = daily); the rest are default generation settings (SMK color/facet tuning). max_regions_per_color = 0 means unlimited.';

insert into public.generator_config (id) values (1) on conflict (id) do nothing;

alter table public.generator_config enable row level security;

-- Admin-only: no anon/authenticated policy, so RLS denies everyone but service_role
-- (which bypasses RLS but still needs the base grant below, same as the other tables).
grant usage on schema public to service_role;
grant select, insert, update on public.generator_config to service_role;

-- Cadence is now an arbitrary day count (see cadence_days above), not just the two
-- fixed presets, so widen rotation_schedule's label to allow a 'custom' value too.
alter table public.rotation_schedule drop constraint rotation_schedule_cadence_check;
alter table public.rotation_schedule add constraint rotation_schedule_cadence_check check (cadence in ('daily', 'weekly', 'custom'));
