-- Tracks when a painting's puzzle has actually gone live to end users (entered the
-- rotation schedule), as opposed to merely being previewed/generated in the control
-- panel. The generator's "avoid repeats" check is against this, not against every
-- painting row that was ever created (a discarded draft shouldn't block reuse).

alter table public.paintings add column used_at timestamptz;

comment on column public.paintings.used_at is 'Set when this painting''s puzzle is scheduled into rotation_schedule (i.e. actually shown to end users). Null means it has only ever been previewed/drafted. The generator excludes non-null rows when picking new SMK candidates.';

create index paintings_used_at_idx on public.paintings (used_at);
