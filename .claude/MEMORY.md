# Agents — project memory

Durable operational facts for the `agents-skills` repo. Pointers only, never secret values.

## Layout & live symlinks

Verified 2026-09-15 — this repo is edited here; `~/.claude` follows via symlink.

- `agents/` → `~/.claude/agents` (symlink) — agent definitions load from here
- `personas/drag-queen.md` → `~/.claude/output-styles/drag-queen.md` (symlink) — the active output style
- `skills/` is its own git repo (nested), remote separate from the parent — `git -C skills remote -v`
- `_claudecode-root-config/` was deleted 2026-09-15 — a dead snapshot of the pre-`~/Dev` workspace root, never symlinked, never read. Recoverable from history at `ab5e697` if ever needed.

## Where Claude Code config actually lives

- Model, theme, `outputStyle`, plugins, statusline — `~/.claude/settings.json`
- Rules and routing — `~/.claude/CLAUDE.md` (global) + `~/Dev/CLAUDE.md` (workspace map)
- Response voice **and response shape** — `personas/drag-queen.md`. Tone/structure changes go here, nowhere else.
