# Agent Skills

Version-controlled home for the skills I've written for my AI agents, split by
agent runtime.

```
skills/
├── claude/     # Claude Code skills — symlinked into ~/.claude/skills
└── hermes/     # Hermes agent skills
```

**Scope: personal, hand-written skills only.** Skills authored by someone else —
a vendor, a plugin marketplace, an installer, or a curator — stay where their
tooling manages them. Vendoring those here just creates duplicates that go stale
the moment upstream ships an update.

Quick test before adding something: check `metadata.author` in its `SKILL.md`.
If it isn't you, it doesn't belong in this repo. When there's no author field,
ask whether anything upstream would ever overwrite it — if nothing owns it, it's
yours.

### Consumers

The `webdeveloper` agent (`~/.claude/agents/webdeveloper.md`) and
`~/Dev/Agents/developer/CLAUDE.md` invoke skills **by name** via the `Skill`
tool. Neither points at a filesystem path, so nothing there breaks when a skill
moves between this repo and an upstream install.

## Layout

One directory per skill, containing a `SKILL.md` with YAML frontmatter plus
whatever references, scripts, or assets it needs:

```
claude/my-skill/
├── SKILL.md
├── references/
└── scripts/
```

The `description` is what the agent matches against when deciding whether to
load the skill, so write it as trigger phrases, not prose.

## Claude Code

`~/.claude/skills/` is a real directory holding a mix of sources. Personal
skills are individual symlinks into this repo; third-party skills sit alongside
them as plain directories, owned by whoever ships them.

### Personal — versioned here, symlinked out

| Skill | What it does |
| --- | --- |
| `spec-driven-workflow` | Plan → Spec → Execute lifecycle for non-trivial features |
| `project-memory` | Read/write a project's `.claude/MEMORY.md` — durable operational facts across sessions |

### Third-party — installed, never vendored

The other 20 skills in `~/.claude/skills/` come from
[`Leonxlnx/taste-skill`](https://github.com/Leonxlnx/taste-skill) (12 design and
image-gen skills) and
[`vercel-labs/agent-skills`](https://github.com/vercel-labs/agent-skills) (8
Vercel skills). Both are managed by the `skills` CLI, which knows each skill's
origin and can update it in place.

See **[SOURCES.md](SOURCES.md)** for exact install commands and version notes.

```sh
npx skills list -g    # what's installed and where it came from
npx skills update     # pull upstream changes
```

Plugin-provided skills (figma, dataviz, artifact-\*, …) are managed by the plugin
marketplace and never appear in `~/.claude/skills` at all.

### Adding a personal skill

```sh
mkdir -p claude/my-skill && $EDITOR claude/my-skill/SKILL.md
ln -s ~/Dev/Agents/skills/claude/my-skill ~/.claude/skills/my-skill
```

Claude Code picks it up on the next session. Per-skill symlinks are deliberate —
they let vendor skills and personal skills coexist in one directory.

## Hermes

See [`hermes/README.md`](hermes/README.md).

## Setup on a new machine

```sh
git clone <remote> ~/Dev/Agents/skills
mkdir -p ~/.claude/skills
for s in ~/Dev/Agents/skills/claude/*/; do
  ln -sfn "$s" ~/.claude/skills/"$(basename "$s")"
done
```

Third-party skills are reinstalled from their own sources, not from here.
