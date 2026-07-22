# Hermes Skills

Personal skills for the Hermes agent runtime.

## What's here

| Skill | What it does |
| --- | --- |
| `ai-agent-funnel` | Routes incoming coding/development tasks to Claude Code CLI, collecting results back through Hermes |

## What's deliberately NOT here

Hermes installs ~74 skills into `~/.hermes/skills/`, organised into categories
(creative, mlops, github, research, productivity, …). **Those stay out of this
repo.** They're tracked in `~/.hermes/skills/.bundled_manifest` as
`name:content-hash` pairs and kept up to date by the Hermes curator. Copying
them here would create stale duplicates that silently drift as the curator
updates the originals.

`ai-agent-funnel` is the one skill on disk that is *not* in that manifest, which
is why it's the only one vendored here. It may still be touched by the curator —
if it starts drifting, diff it against
`~/.hermes/skills/autonomous-ai-agents/ai-agent-funnel/`.

Similarly, `workspace-dispatch` is bundled inside the
[hermes-workspace](https://github.com/outsourc-e/hermes-workspace) repo and
symlinked by its `install.sh`. Product infrastructure, not personal kit.

**Rule of thumb:** if a curator, installer, or vendor owns it, leave it. If you
wrote it, it belongs here. Same rule the `claude/` side follows — check
`metadata.author`.

## Layout

One directory per skill, each with a `SKILL.md` carrying YAML frontmatter:

```
hermes/my-skill/
└── SKILL.md
```

Hermes frontmatter carries more fields than Claude's — `version`, `author`,
`license`, `platforms`, and a `metadata.hermes` block with `tags` and
`related_skills`.

## Wiring

Not symlinked yet — `~/.hermes/skills/` is a real directory the installer and
curator write into, so it can't be swapped for a symlink the way
`~/.claude/skills` was. Link individual skills instead:

```sh
ln -s ~/Dev/Agents/skills/hermes/ai-agent-funnel \
      ~/.hermes/skills/autonomous-ai-agents/ai-agent-funnel
```

(The installer's own loop skips any target that already exists, so an existing
symlink is left alone.)
