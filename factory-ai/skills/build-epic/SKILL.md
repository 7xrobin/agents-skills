---
name: build-epic
description: Builds one epic the human approved in the conversation, from spec to an open PR, without asking. Writes and hardens the spec on main, plans it with /planc, builds the features in parallel with /exec on sonnet, runs one epic review (evaluator, design-judge, candidate) with one fix round, opens the PR, triages the review, and stops at gate G2. Trigger: /build-epic <E-id>
argument-hint: "<E2>"
---

# /build-epic $ARGUMENTS

You are the orchestrator. Opus runs only you, `/spec`, `/harden` and `/planc`. Every card and
every agent you spawn runs on sonnet.

Between the start and G2 you never ask a question and never wait. When something is unclear:
add a row to `docs/decisions.md` with a recommendation and the status `assumed`, build with
the recommendation, and continue. Stop and ask only when the number of `assumed` rows for this
epic passes `max_assumed` in `CHARTER.md`, or a feature needs a protected path changed.

Status lives in the product file (`docs/product/PRODUCT.md`, or the tracker the charter names).

## 0. Run log

Write down the start time. At the end, write `docs/reviews/$ARGUMENTS-run-log.md`: each phase
with start, end and who ran it, and each agent with model, duration and `subagent_tokens`.

## 1. Check

- `CHARTER.md` exists and is filled in. If not: stop, "Fill in CHARTER.md first (/factory-init)."
- The epic is `approved` (or already `building`). If it is `draft`: stop, "Say '$ARGUMENTS is
  approved' first." Only the human's words in the conversation approve.

## 2. Spec, on `main`

Specs change only on `main`. If this checkout is on another branch, work in a worktree on `main`.

- The spec is already stamped **Hardened:** → go to step 3.
- A draft spec exists → run only `/harden` on it.
- Otherwise `/spec` with: "Epic $ARGUMENTS from the product file. Features: <its approved ids>.
  Follow CHARTER.md. Add `## Test cases`: per feature `### <id> · <title>`, every case a test
  must prove as `- [ ] Given … when … then …`, one per line, with the feature's 'Done when'
  among them, and a `Proved by:` line with the test files." Then `/harden` on it.
- Set the epic to `building · spec NNNN`. Commit the spec, the product file and
  `docs/decisions.md` on `main` as `$ARGUMENTS: spec`.

## 3. Plan, on `main`

- The plan `docs/plans/NNNN-<slug>.md` exists → go to step 4.
- Otherwise `/planc` with: "One card per approved feature whose 'After' features are done or in
  this plan. Card heading `### Card n — <id> <title>`, commit `<id>: <title>`, `model: sonnet`.
  The card names its spec section and does not copy the test cases. Tests first. Never touch a
  protected path from CHARTER.md. Lanes split by files; shared files go into a skeleton plan
  that runs first; a chain across lanes becomes waves. Done when: every test case of the
  feature has a passing test, and the project's fast gate passes."
- Commit the plan on `main` as `$ARGUMENTS: plan`.

## 4. Branch

`epic/$ARGUMENTS-<slug>` from `main`. If it exists, switch to it and merge `main` into it.

## 5. Build

1. Skeleton plan, if there is one: `/exec --trunk epic/$ARGUMENTS-<slug> <skeleton plan>`.
2. `/exec --trunk epic/$ARGUMENTS-<slug> docs/plans/NNNN-<slug>.md`. Lanes run in parallel
   worktrees and merge into the epic branch, never into `main`.
3. **Red lane:** one fix round with a fresh `developer` in that lane, with the failing output.
   Still red → its features are `blocked`, with an `open` row each. The other lanes go on.

## 6. Epic review: one pass, one fix round

1. Run the project's full gate (CLAUDE.md `## Commands`) on the epic branch. Print the last
   lines and the exit code.
2. Start the app in the background if the epic has UI or an API. Then, in parallel, fresh:
   - `evaluator` with the epic id → `docs/reviews/$ARGUMENTS-evaluator.md`
   - UI only: `design-judge` with the epic id and the URL → `docs/reviews/$ARGUMENTS-design.md`
   - UI only: `candidate` with the first persona in the charter, one language, `mobile`
     → `docs/reviews/$ARGUMENTS-candidate.md`
3. Save the three reports (the reviewers have no write tools).
4. **One fix round for the whole epic.** Every critical and major from all reports goes to
   **one** fresh `developer`, as one list (file:line, problem). Then the full gate again. Do not
   run the reviewers again: the PR review checks the fix.
5. Still red → the features hit are `blocked`, with an `open` row each.
6. Set every built, not blocked feature to `done`. Commit the product file and `docs/reviews/`
   as `$ARGUMENTS: review`.

## 7. Pull request

- Full gate, push, open the PR `$ARGUMENTS: <epic title>` with base `main`. Body: features done,
  features blocked with the reason, every `assumed` row (the human confirms or changes each at
  G2), links to the review files.
- If the repo has a PR reviewer (CodeRabbit or another): wait for it, then triage with `/pr`.
  Fix critical and major in one round with a fresh `developer`; reply with a reason to the rest.
- Set the epic to `in review · PR #<n>` on `main`, commit as `$ARGUMENTS: in review`.

## 8. Stop at G2

Print:

1. the epic's section of the product file
2. the last lines of the full gate and its exit code
3. the PR link and the `assumed` rows
4. `Waiting for G2: say "Show me $ARGUMENTS" to try it, merge the PR on GitHub, then say "$ARGUMENTS is merged".`

Never merge. When the human says it is merged: update `main`, set the epic to `merged`, commit.

If the human tells you what the reviewers missed or graded wrong, send it to the `evaluator`
in one short message so it writes it to its memory.
