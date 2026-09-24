-- A small thumbnail rendition of each puzzle's reference photo, alongside the existing
-- full-resolution reference_png_storage_path. SMK originals run up to ~19MB; the app's
-- history/archive grid only ever needs a few-hundred-px square preview of each, so
-- pointing those at a real thumbnail instead of the full photo avoids downloading (and,
-- on mobile, decoding) tens of MB just to render a row of small squares.
--
-- Nullable-in-effect via the '' default (same convention as svg_storage_path/
-- reference_png_storage_path): existing rows backfill to '' and the app falls back to
-- the full reference image for those; the generator backend fills this in for every
-- puzzle it publishes going forward.

alter table public.puzzles add column reference_thumbnail_storage_path text not null default '';

comment on column public.puzzles.reference_thumbnail_storage_path is 'Key into the "puzzles" storage bucket for a small (few-hundred-px) JPEG thumbnail of the reference photo, used for grid/list previews instead of the full-resolution reference_png_storage_path. Empty string on puzzles published before this column existed.';
