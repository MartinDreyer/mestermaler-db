-- The reference photo's pixel dimensions, captured once at publish time from the same
-- decode the generator already does to build reference_thumbnail_storage_path (see
-- paintbynumbersgenerator-master/backend/src/publish.ts's createThumbnail). Lets the app
-- size a loading/reveal placeholder (the "ghost" shown before the real image has
-- loaded — see pnb-app's .finalImageGhost / #menuTodayThumb) to the painting's actual
-- aspect ratio up front, instead of guessing a generic ratio and visibly resizing once
-- the real image loads, or having to fetch+decode an image just to learn its shape.
--
-- Nullable-in-effect via the 0 default (same convention as reference_thumbnail_storage_path):
-- existing rows backfill to 0/0 and the app falls back to a generic aspect ratio for
-- those; the generator backend fills this in for every puzzle it publishes going forward.

alter table public.puzzles add column reference_width integer not null default 0;
alter table public.puzzles add column reference_height integer not null default 0;

comment on column public.puzzles.reference_width is 'Reference photo width in pixels, 0 on puzzles published before this column existed.';
comment on column public.puzzles.reference_height is 'Reference photo height in pixels, 0 on puzzles published before this column existed.';
