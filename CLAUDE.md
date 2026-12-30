# CLAUDE.md

[README.md](README.md) covers the schema, running it locally, and how migrations reach the hosted project.

- **Branches:** feature branch → PR to `develop` → PR from `develop` to `main`. Branch rules enforce it.
- **Never without the owner asking:** apply migrations to the hosted project, or change its data.
  Never run `supabase db reset` against it.
- Locally, prefer `supabase migration up`: `db reset` deletes every local puzzle.
- New tables need explicit grants as well as row level security policies; see the existing migrations.
- Open work for all three repos is tracked in `TODO.md` and `ROADMAP.md` in the sibling `pnb-app` repo.
