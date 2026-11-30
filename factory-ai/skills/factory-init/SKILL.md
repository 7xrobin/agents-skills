---
name: factory-init
description: Sets up the factory-ai loop in the current project. Copies the templates (CHARTER.md, PRODUCT.md, decisions.md, .claude/settings.json, the CLAUDE.md sections) without overwriting anything, links the factory-ai agents and skills into the project's .claude/, and says what the human must fill in. Idempotent. Trigger: /factory-init (--dry previews)
argument-hint: "[--dry]"
---

# /factory-init

Source folder: `~/Dev/Agents/factory-ai` (below: `$F`). Target: the root of the current git
repo (`git rev-parse --show-toplevel`). If the current folder is not a git repo, stop and
offer `git init`.

With `--dry`: print the table of step 4 and change nothing.

## 1. Templates (never overwrite)

| From `$F/templates/` | To the project | If it already exists |
|---|---|---|
| `CHARTER.md` | `CHARTER.md` | leave it, report "kept" |
| `PRODUCT.md` | `docs/product/PRODUCT.md` | leave it |
| `decisions.md` | `docs/decisions.md` | leave it |
| `settings.json` | `.claude/settings.json` | **merge**: add the missing `permissions.deny` entries and `env` keys; never remove or change an existing key. Show the diff |
| `CLAUDE.md` | `CLAUDE.md` | **append** only the sections whose heading is missing |

Also create empty `docs/specs/`, `docs/plans/`, `docs/reviews/` (with a `.gitkeep`).

## 2. Agents and skills

For each file in `$F/agents/` and each folder in `$F/skills/` (except `factory-init`), create a
symlink in the project's `.claude/agents/` or `.claude/skills/`. If a file with that name
already exists and is not that symlink, leave it and report a conflict.

Symlinks keep one copy: a fix in `$F` reaches every project at once.

## 3. Checks

- The global skills `/spec`, `/harden`, `/planc` and `/exec` exist in `~/.claude/skills/`. If one
  is missing, report it: the loop needs them.
- `gh auth status` works, if the project has a GitHub remote.

## 4. Report

One table: each path, and `created` / `kept` / `merged` / `linked` / `conflict`. Then:

"Fill in before /scope:
1. `CHARTER.md`: goal, users, product rules, protected paths, personas, `max_assumed`.
2. `CLAUDE.md` `## Commands`: the fast gate and the full gate.
3. Add each protected path from the charter to `permissions.deny` in `.claude/settings.json`.
Restart Claude Code inside the repo so the agents load. Then /scope."

Do not commit. The human reviews the files first.
