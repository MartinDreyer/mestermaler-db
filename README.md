# mestermaler-db

The Supabase project behind MesterMaler: tables, access rules and file storage. The
[generator](https://github.com/MartinDreyer/mestermaler-generator) writes here, and the
[app](https://github.com/MartinDreyer/mestermaler-app) reads. The app's README explains how the three repos fit
together.

## Run it locally

Needs Docker Desktop and the [Supabase CLI](https://supabase.com/docs/guides/local-development/cli/getting-started).

```
supabase start           # start; prints the URL and keys (again with: supabase status)
supabase migration up    # apply new migrations and keep the data
supabase db reset        # wipe the local database and rebuild it from the migrations
supabase stop
```

The ports differ from Supabase's defaults, so another project can run at the same time: API `54331`,
Postgres `54332`, Studio [54333](http://127.0.0.1:54333), mail `54334`.

## What's in it

| Table | Holds |
|---|---|
| `paintings` | One row per SMK artwork. `smk_object_number` is its key at SMK, `used_at` is set once it has been scheduled, `ai_summary` is an optional text about it. |
| `puzzles` | One row per puzzle: its `palette` (`[{"num": 0, "rgb": [33, 26, 23]}, …]`), generation `settings`, the storage paths of its files, the photo's size, and `status` (`draft` or `published`). |
| `rotation_schedule` | Which puzzle is shown when. The current one is the row where now is between `active_from` and `active_until`. |
| `generator_config` | One row with the weekly fill's settings: on or off, days per puzzle, colours, region limits. |

The storage bucket `puzzles` is publicly readable and holds each puzzle's SVG, reference photo and
thumbnail, in a folder named after the puzzle's id.

**Access:** the app uses the publishable key and can only read published puzzles, their paintings and
their schedule rows. All writes need the secret key, which only the generator has. It must never end
up in the app or in git.

## Change the schema

1. On a feature branch: `supabase migration new <name>`, write the SQL, and try it with `supabase migration up`.
2. Open a PR to `develop`, then one from `develop` to `main`. GitHub refuses other routes. CI applies
   every migration to an empty database and checks that anonymous users can read but not write.
3. Run it on the hosted project, as below. Merging alone never changes the hosted database. If the
   generator or the app needs the change, apply it before you ship them.

Never edit a migration that has been applied. To undo one, write a new one.

## Hosted migrations

GitHub → **Actions → Hosted migrations → Run workflow**, on `main`:

- **Show pending** lists what the hosted project doesn't have yet. It changes nothing.
- **Apply** shows the same list, waits for **Review deployments → Approve**, then applies it.

### One-time setup

| GitHub environment | Secret | Used for |
|---|---|---|
| `production-read` | `SUPABASE_READONLY_DB_URL` | Show pending. It can read the list of applied migrations and nothing else, so it needs no approval. |
| `production` (asks for approval) | `SUPABASE_ACCESS_TOKEN`, `SUPABASE_DB_PASSWORD` | Apply |

1. In the Supabase dashboard's SQL editor, create the read-only user with a long password of your own
   (letters and digits only, since it goes into a URL):

   ```sql
   create role migration_reader with login password 'YOUR-PASSWORD' noinherit;
   grant usage on schema supabase_migrations to migration_reader;
   grant select on supabase_migrations.schema_migrations to migration_reader;
   ```

2. In the dashboard, open **Connect** and copy the **Session pooler** connection string (GitHub can't
   reach the direct one). In it, replace the user `postgres.<project>` with `migration_reader.<project>`
   and fill in that password. Save the result:

   ```
   gh secret set SUPABASE_READONLY_DB_URL --env production-read --repo MartinDreyer/mestermaler-db
   ```

3. Create an access token at https://supabase.com/dashboard/account/tokens, and find or reset the
   database password under **Project Settings → Database**. Save both:

   ```
   gh secret set SUPABASE_ACCESS_TOKEN --env production --repo MartinDreyer/mestermaler-db
   gh secret set SUPABASE_DB_PASSWORD --env production --repo MartinDreyer/mestermaler-db
   ```
