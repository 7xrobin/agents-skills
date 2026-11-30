## Commands

<!-- The agents read these. Fill in the real commands of this project. -->

| Gate | Command | What |
| ---- | ------- | ---- |
| fast | `<e.g. pnpm typecheck && pnpm lint && pnpm test>` | Types, lint, unit tests. Before every commit |
| full | `<e.g. pnpm test && pnpm e2e>` | Fast + e2e. On the epic branch before the PR |
| dev  | `<e.g. pnpm dev>` | Runs the app (URL: `<http://localhost:3000>`) |

## How we work (factory-ai)

- Read `CHARTER.md` first. The loop and the roles: `~/Dev/Agents/factory-ai/README.md`.
- Build only features with status `approved` in `docs/product/PRODUCT.md`.
- Unclear → a row in `docs/decisions.md` with a recommendation, status `assumed`, and build
  with it. Never decide a product question alone, never change a protected path.
- Tests first. E2e tests test flows (few); unit tests test cases (many). No duplicates.
- Commit by pathspec. Message `<feature id>: <title>`.
- Specs and plans are written on `main`.
