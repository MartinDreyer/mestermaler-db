# AGENTS.md

Rules and guidance for coding agents in this repo. [README.md](README.md) covers the schema, running it
locally, and how migrations reach the hosted project. `CLAUDE.md` only imports this file; make changes here.

## Shipping changes: always this way

1. Update `develop` and branch from it: `git switch develop && git pull && git switch -c <type>/<short-name>`
   (`feat/`, `fix/`, `docs/`, `chore/`).
2. Run the tests, and update the docs in the same branch (next section).
3. Open a PR to `develop` and wait for green checks.
4. To ship, open a PR from `develop` to `main`. **Merge it only when the owner has asked to ship.** Merging
   doesn't change the hosted database; the owner runs *Hosted migrations* for that.

This also goes for urgent fixes and one-line changes. GitHub refuses direct pushes, and any PR to `main` that
isn't from `develop`. If something blocks you, fix the cause or tell the owner. Never bypass, weaken or
switch off a branch rule, a required check or a test. If several repos change together, ship the database
first, then the generator, then the app.

## Docs: part of every change

A change isn't done while a doc still describes the old behaviour. Before you open the PR:

- Search the Markdown files, workflow comments and `.env.example` files, in **all three repos**, for what
  you changed: commands, file names, settings, secrets, table columns, behaviour. Fix or delete what is no
  longer true. If another repo's docs need it, open a PR there too.
- Each fact has one home. Link to it instead of repeating it. A migration that changes a table, column
  or access rule also updates "What's in it" in the README.
- Open work for all three repos is in `TODO.md` and `ROADMAP.md` in the `mestermaler-app` repo. Delete the line when
  something ships, and add one when new work is agreed. Don't start a list here.
- Run the commands and open the links you add or change.
- Keep it short and in plain words. Describe how things are now; git has the history.
- In the PR description, say which docs you updated, or that none needed it.

## Never without the owner asking

- Run *Hosted migrations* → Apply, or change the hosted project or its data in any other way. Never run
  `supabase db reset` against it.
- Put a secret in a file, a log or a PR. The repos are public.

## Working on the schema

- Never edit a migration that has been merged. Write a new one.
- Locally, prefer `supabase migration up`: `db reset` deletes every local puzzle.
- New tables need explicit grants as well as row level security policies; see the existing migrations.
