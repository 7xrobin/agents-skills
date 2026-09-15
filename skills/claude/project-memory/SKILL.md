---
name: project-memory
description: Read and maintain a project's persistent memory file (.claude/MEMORY.md) — durable operational facts like admin panel URLs, deploy steps, verified commands, environment layout, gotchas, and decisions. Use at the START of work in a project to load context, and AFTER any task that produced a durable fact worth reusing next session (gained access to a dashboard, ran a deploy, found a non-obvious command, hit a trap that cost time, made an architectural decision). Also use when the user says "remember this", "save this for next time", "write this down", "update project memory", or asks what you already know about a project.
---

# Project memory

A single low-token file per project holding facts that stay true across sessions.
It is a **cache of operational knowledge**, not documentation and not a changelog.

## Where it lives

Resolve the project root: git repo root (`git rev-parse --show-toplevel`) if in a repo,
otherwise the working directory the session opened in. Then:

| File | Committed? | Holds |
|---|---|---|
| `.claude/MEMORY.md` | yes | facts useful to anyone on the team |
| `.claude/MEMORY.local.md` | **no** — gitignored | machine-specific paths, personal accounts, local ports |
| `.claude/memory/<topic>.md` | yes | overflow detail, one topic per file |

Monorepo with independent sub-apps (e.g. `kyron/` holding `kyron-core`, `kyron-landing`):
keep memory at the **outermost** root that covers the work, with per-app facts tagged
`[kyron-core]` inline. Only split into `.claude/memory/<app>.md` once one app exceeds ~15 lines.

## Reading (start of work)

1. Read `.claude/MEMORY.md`. If absent, do nothing — do not create it speculatively.
2. Read `.claude/MEMORY.local.md` if present.
3. Follow a `.claude/memory/<topic>.md` pointer **only** when the current task touches that topic.
4. Treat entries as *last known true*, not verified. Anything with a `⚠` marker or a stale
   `(v: date)` gets re-checked before you rely on it. If reality disagrees, fix the entry.

## Writing (after a task)

Write only facts that are **durable** (true next week), **non-derivable** (not obvious from
reading the code or `git log`), and **reusable** (you'd otherwise re-discover them).

Write it: verified working commands, admin/dashboard URLs and *how* access is granted,
deploy pipeline and its gotchas, env-var names and which file/vault holds them, service
accounts and their owners, why an approach was rejected, traps that cost you time.

Skip it: anything in the code, package.json scripts, README, or git history; one-off task
state; speculation; a narration of what you did this session.

### Entry format — one line, no prose

```
- <fact> — <how/where>            # neutral fact
- ⚠ <fact> — <workaround>         # trap or fragile thing
- <fact> — <how/where> (v: 2026-08-03)   # date ONLY when it rots (versions, quotas, keys rotated)
```

Before writing: scan the file for an entry that already covers it — **update in place**,
never append a duplicate. Delete entries proven wrong. Keep the file under **200 lines**;
past that, move the largest section to `.claude/memory/<topic>.md` and leave one pointer line.

Full section template and worked examples: `reference/template.md`.

## Decision records — the deep store

Projects using the `spec-driven-workflow` skill keep full decision records at
`specs-flow/decisions/decision-NNN-<slug>.md`. These two stores answer different questions and
must not be merged:

| Store | Holds | Read when |
|---|---|---|
| `specs-flow/decisions/` | the immutable **why** — options, trade-offs, consequences, date; scoped to one feature | revisiting that choice |
| `.claude/MEMORY.md` | what is **currently true**, one line per fact | start of every session |

Rules:

- A decision earns a memory line only when it constrains **unrelated** future work. Most do not.
- **Ask the user before promoting one.** This file is loaded every session, so a generously
  promoted line taxes all future work. Propose the exact line; let them approve or decline.
- Write a **pointer, never a copy of the body**:
  `- <standing rule> — see specs-flow/decisions/decision-NNN-<slug>.md`
- When a decision is superseded, **edit the existing line in place**. Never append a second,
  contradicting line — a self-contradicting memory file is worse than no memory file.
- Flow is **one-way**: decisions → memory. Never copy memory entries back into decision records.

When reading at the start of work, treat a pointer line as sufficient: follow it into
`specs-flow/decisions/` only when the current task actually touches that decision.

## Safety — non-negotiable

**Never write a secret value into any memory file**, including the gitignored one.
Banned: passwords, API keys, tokens, private keys, session cookies, OAuth client secrets,
connection strings containing credentials, 2FA seeds, and real end-user PII.

Record the **pointer**, never the payload:

```
- Admin panel: https://admin.kyron.app — Google SSO, founder accounts only; ask Felipe for an invite
- Supabase service key: env var SUPABASE_SERVICE_ROLE_KEY, value in 1Password → "Kyron / Supabase"
- Local env: .env.local (gitignored) — copy .env.example and fill from 1Password
```

Before every write, run the scanner and fix anything it flags:

```bash
bash ~/.claude/skills/project-memory/scripts/scan-secrets.sh <file>
```

It exits non-zero on a hit. A hit is a **stop**, not a warning — rewrite as a pointer and re-run.
The scanner is a net, not a guarantee: if a fact feels sensitive and you can't reduce it to a
pointer, leave it out and tell the user.

Also on write:
- Ensure `.claude/MEMORY.local.md` is gitignored (add the line if missing, at repo root `.gitignore`).
- **Commit memory files when it fits the work** — with the change that produced the fact, or as
  their own `docs(memory):` commit. Run the scanner first: a tracked memory file is as public as
  any other, and committing is the step that makes a mistake expensive to undo.
- **Never push them unless asked.** Committing is local and reversible; pushing is outward-facing
  and a fact that needs walking back is far cheaper to fix before it leaves the machine.
- Creating `.claude/MEMORY.md` for the first time in a repo: say so in your response so the user
  knows a new tracked file appeared.

## Reporting

After updating, state it in one line: which file, and the entries added or changed.
Don't paste the whole file back.
