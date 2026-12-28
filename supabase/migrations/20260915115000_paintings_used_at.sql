-- paintings.used_at existed in the running local database (set by
-- backend/src/publish.ts's scheduleRotation whenever a painting's puzzle actually gets
-- scheduled) but was never captured in a tracked migration — a schema-drift gap
-- discovered when `supabase db reset` rebuilt the database strictly from migrations and
-- the column came up missing. Backfilling it here as its own migration, ordered before
-- the ai_summary one, so `db reset` reproduces the real schema going forward.
--
-- Null = never scheduled into rotation (still a candidate for a future puzzle);
-- non-null = the moment it was scheduled. listUsedSmkObjectNumbers() filters on this to
-- avoid picking the same SMK painting twice.

-- "if not exists" because 20260901120153_track_painting_usage.sql, merged separately,
-- adds the same column first; without it a fresh database fails on this migration.
alter table public.paintings add column if not exists used_at timestamptz;

comment on column public.paintings.used_at is 'Set when this painting''s puzzle is actually scheduled into rotation (see scheduleRotation in backend/src/publish.ts). Null means still unused/available as a candidate for a future puzzle.';
