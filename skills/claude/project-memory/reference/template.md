# MEMORY.md template and examples

Copy the skeleton, keep the section order, **delete sections you have no facts for**.
Empty headers cost tokens and teach nothing.

## Skeleton

```markdown
# <Project> — agent memory

Facts that stay true across sessions. One line each. No secrets, only pointers.
Last touched: 2026-08-03

## Layout
<what lives where, what each piece is, what it talks to>

## Commands
<verified working commands only — not everything in package.json>

## Access
<URLs, who can get in, how access is granted, where creds are stored>

## Deploy
<pipeline, triggers, rollback, who can push the button>

## Gotchas
<traps that cost time; each one prefixed ⚠>

## Decisions
<why things are the way they are; dated; includes rejected options>

## More
<one-line pointers to .claude/memory/*.md — only when a section outgrew this file>
```

## Worked example

```markdown
# Kyron — agent memory

Facts that stay true across sessions. One line each. No secrets, only pointers.
Last touched: 2026-08-03

## Layout
- kyron-core — Django API + Postgres, the source of truth for portfolios
- kyron-landing — Next.js marketing site on Vercel, no backend of its own
- meu-kyron — React Native (Expo) client, talks to kyron-core over REST
- interviewer — internal research tool, not user-facing, safe to break

## Commands
- kyron-core tests: `uv run pytest -x` from kyron-core/ — plain `pytest` misses the venv
- kyron-landing dev: `pnpm dev` on :3000; `pnpm build` before pushing, Vercel fails on type errors
- meu-kyron: `npx expo start --tunnel` — LAN mode fails on the office network

## Access
- Admin panel: https://admin.kyron.app/django-admin — Google SSO, staff flag required; Felipe grants it
- Supabase project "kyron-prod": dashboard access via team invite, ask Robin
- Sentry org "kyron" — all three founders are owners
- Secrets live in 1Password vault "Kyron"; env var names are listed in each app's .env.example

## Deploy
- kyron-landing: auto-deploys from `main` on Vercel; PRs get preview URLs
- kyron-core: manual — `fly deploy` from kyron-core/, needs FLY_API_TOKEN in the shell (1Password → "Kyron / Fly")
- ⚠ migrations do NOT run on deploy — `fly ssh console -C "python manage.py migrate"` after
- Rollback: `fly releases` then `fly deploy --image <previous>`

## Gotchas
- ⚠ Postgres is on the Fly private network — local scripts need `fly proxy 5432` first
- ⚠ Expo dev build breaks after any native dep change; rebuild with `eas build --profile development`
- ⚠ kyron-vault (Obsidian) is synced by Obsidian Git — never commit or push in it manually

## Decisions
- 2026-06 chose Fly over Railway for kyron-core — needed EU region pinning for GDPR
- 2026-07 rejected moving landing to Astro — team velocity in Next.js outweighed the bundle win

## More
- Design system, palette, component patterns → .claude/memory/landing-design.md
```

## Judgement calls

**Update vs. append.** A changed deploy step *replaces* the old line. Only keep history when
the old state explains a live constraint — then it belongs in Decisions, dated.

**Gotcha vs. Decision.** "It breaks unless you do X" is a Gotcha. "We chose X over Y because Z"
is a Decision. If it's both, write the Gotcha and let the Decision carry the reasoning.

**Local vs. shared.** Would a new teammate on a different laptop benefit? → `MEMORY.md`.
Is it your path, your port, your personal account? → `MEMORY.local.md`.

**When in doubt, leave it out.** A short trusted file beats a long file agents learn to skim.
