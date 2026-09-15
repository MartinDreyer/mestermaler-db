-- A short, LLM-researched (web search) blurb about the painting or its painter,
-- generated once when the painting is first pulled from SMK and shown to end users on
-- the puzzle's completion screen alongside an "AI-generated" disclaimer. Nullable: only
-- ever set best-effort by the generator backend (see backend/src/enrichment.ts) — a
-- missing ANTHROPIC_API_KEY or a failed request must never block puzzle generation, so
-- older/failed rows simply have no blurb and the app hides that section entirely.

alter table public.paintings add column ai_summary text;

comment on column public.paintings.ai_summary is 'Short (2-4 sentence) blurb about the painting/painter, generated once via an LLM with web search when the painting is first pulled from SMK. Null if enrichment was skipped (no API key) or failed. Always shown with an AI-generated disclaimer.';

-- Already covered by the existing "grant select ... on public.paintings ... to anon,
-- authenticated" (init migration) and the RLS policy scoping to paintings behind a
-- published puzzle — no new grant/policy needed for this column.
