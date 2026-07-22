# Third-Party Skill Sources

Skills installed from other people's repos. **Not vendored into this repo** —
they're managed by the [`skills`](https://www.npmjs.com/package/skills) CLI,
which tracks each skill's source and can update it in place. Copying them here
would strand them at whatever version we happened to snapshot.

Reinstall everything on a new machine with the commands below.

## Leonxlnx/taste-skill

<https://github.com/Leonxlnx/taste-skill> — design taste, visual direction, and
image-generation skills. Powers the `webdeveloper` agent's design work.

```sh
for n in brandkit design-taste-frontend full-output-enforcement gpt-taste \
         high-end-visual-design image-to-code imagegen-frontend-mobile \
         imagegen-frontend-web industrial-brutalist-ui minimalist-ui \
         redesign-existing-projects stitch-design-taste; do
  npx skills add Leonxlnx/taste-skill -g -y -a claude-code -s "$n"
done
```

`-s` takes a single skill name, so it needs a loop — a comma-separated list is
rejected.

**Skills:** `brandkit`, `design-taste-frontend`, `full-output-enforcement`,
`gpt-taste`, `high-end-visual-design`, `image-to-code`,
`imagegen-frontend-mobile`, `imagegen-frontend-web`, `industrial-brutalist-ui`,
`minimalist-ui`, `redesign-existing-projects`, `stitch-design-taste`

### Version note

`design-taste-frontend` is **v2 (experimental)** — a 1206-line rewrite that
replaced the 226-line v1. Upstream preserves the old one as
`design-taste-frontend-v1`; we deliberately don't install it. v2 adds brief
inference, a dark-mode protocol, a redesign protocol, and a block library, and
is still iterating, so expect changes on update. See upstream `CHANGELOG.md`.

## vercel-labs/agent-skills

<https://github.com/vercel-labs/agent-skills> — Vercel/Next.js deployment,
performance, and design-review skills.

```sh
npx skills add vercel-labs/agent-skills -g
```

**Skills:** `deploy-to-vercel`, `vercel-cli-with-tokens`,
`vercel-composition-patterns`, `vercel-optimize`, `vercel-react-best-practices`,
`vercel-react-native-skills`, `vercel-react-view-transitions`,
`web-design-guidelines`

Tracked with content hashes in `~/skills-lock.json`.

## Not installed via the CLI

- **Plugin skills** (figma, dataviz, artifact-\*, …) — owned by the Claude Code
  plugin marketplace.
- **Hermes skills** (~74 under `~/.hermes/skills/`) — owned by the Hermes
  curator, hash-tracked in `~/.hermes/skills/.bundled_manifest`.

## Maintenance

```sh
npx skills list -g          # what's installed, and where each came from
npx skills update           # pull upstream changes
```

Upstream updates overwrite local edits. If you need a skill to behave
differently, fork it or write your own under `claude/` rather than editing the
installed copy — an edit made in place will vanish on the next update.
