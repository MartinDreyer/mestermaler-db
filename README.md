# pnb-database

Supabase project for the paint-by-numbers platform. Holds the schema, storage bucket
config, and migrations shared by:

- **`paintbynumbersgenerator-master/backend`** — the generator control panel, which writes
  here using the `service_role` key (pulls paintings from the SMK API, generates puzzles,
  publishes them).
- **`pnb-app`** — the end-user app, which reads here using the `anon` key (fetches
  whichever puzzle is currently active).

## Local dev

Requires Docker Desktop and the [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started) (`brew install supabase/tap/supabase`).

```
supabase start   # boots the local stack
supabase status  # prints URLs + anon/service_role keys
supabase stop     # stops it
```

`supabase db reset` drops and recreates the local database, replaying every migration in
`supabase/migrations/` and then `supabase/seed.sql` (currently empty — real data comes from
the generator, not fixtures).

### Ports

This project's `supabase/config.toml` uses a port block offset from Supabase's defaults
(`54321`-`54329`), because another local Supabase project (`lyrics_database`) already
occupies the defaults on this machine. Both stacks can run at the same time:

| Service          | Port    |
|------------------|---------|
| API (Kong)       | `54331` |
| Postgres         | `54332` |
| Studio           | `54333` |
| Inbucket/Mailpit | `54334` |
| Analytics        | `54337` |
| DB pooler        | `54339` |
| DB shadow (diff) | `54330` |

Studio: http://127.0.0.1:54333

## Schema

- **`paintings`** — one row per artwork pulled from the SMK open API. `smk_object_number`
  is the external key, used by the generator to avoid re-pulling/reusing the same painting.
- **`puzzles`** — one row per generated paint-by-numbers puzzle for a painting.
  - `settings` (jsonb) — whatever generation options were used (colors, facet thresholds, etc).
  - `palette` (jsonb) — `[{"num": 0, "rgb": [33, 26, 23]}, ...]`, the same shape `pnb-app`'s
    frontend already expects for its palette swatches.
  - `svg_storage_path` / `reference_png_storage_path` — object keys in the `puzzles`
    storage bucket.
  - `status` — `draft` while being reviewed in the control panel, `published` once it's
    eligible to be scheduled/shown to users.
- **`rotation_schedule`** — controls which puzzle end users currently see. A row's
  `active_from`/`active_until` window plus `cadence` (`daily`/`weekly`) defines when its
  `puzzle_id` is "the current puzzle". The frontend's query is simply: the schedule row
  (joined to its puzzle and painting) where `now()` falls inside that window.

### Storage

Bucket **`puzzles`** (public read) holds the generated SVG, the reference PNG (revealed on
completion), and any preview PNGs, one object per `puzzle_id`.

### Access model

- `anon`/`authenticated` (used by `pnb-app`) can only `select` `puzzles`/`rotation_schedule`
  rows with `status = 'published'`, and only `paintings` rows referenced by a published
  puzzle — see the RLS policies in
  `supabase/migrations/20260831105430_init_schema.sql`.
- All writes go through `service_role` (used only by the generator backend's server-side
  code — this key must never ship in the app or control-panel frontend JS).

## Env vars other repos need

```
SUPABASE_URL=http://127.0.0.1:54331
SUPABASE_ANON_KEY=<from `supabase status`>
SUPABASE_SERVICE_ROLE_KEY=<from `supabase status`, generator backend only>
```
