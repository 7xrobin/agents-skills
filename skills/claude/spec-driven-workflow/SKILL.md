---
name: spec-driven-workflow
description: Strict four-phase Plan → Spec → Execute → Verify lifecycle for any non-trivial feature, with resumable artifacts under specs-flow/, cost-based model selection, and routing to purpose-built subagents. Use whenever a feature request, enhancement, or sizeable change arrives and the user wants it planned before coding — triggers like "build a feature", "let's plan this", "spec this out", "add X to the app", "implement Y". Also use to resume a feature left unfinished in an earlier session. Do NOT use for trivial one-line fixes, typos, or quick questions.
metadata:
  author: robin
  version: "2.0.0"
---

# Spec-Driven Workflow

Every non-trivial feature follows a strict four-phase lifecycle. **Never write code before the spec is approved.**

All workflow artifacts live under `specs-flow/` (relative to the repo root) with this structure:
```
specs-flow/
  plans/       plan-NNN-<slug>.md
  specs/       spec-NNN-<slug>.md
  tasks/       tasks-NNN-<slug>.md
  decisions/   decision-NNN-<slug>.md
  logs/        log-NNN-<slug>.md
```

If `specs-flow/` does not exist yet, create it on first use.

---

## Resuming In-Progress Work

**Run this check every time this skill is invoked, before creating anything new.** Work spans
sessions; assuming a clean slate silently duplicates or abandons half-finished features.

1. List `specs-flow/logs/`. For each log file, read the **Status** field of every phase block.
2. A feature is **in progress** if any phase status is not `completed`.
3. If an in-progress feature exists, report it to the user — feature ID, title, which phase it
   stalled in — and ask whether to resume it or start something new. **Never silently start a
   new feature while one is open.**
4. To resume, read the artifacts in this order: log (where we stopped) → plan (intent) →
   spec (contract) → tasks (what is actually done).
5. **The tasks file is the authority on completion state**, not the log and not the code.
   Tasks marked `in-progress` may be half-finished — inspect the named files before continuing.
6. **Never re-derive the task split.** If `tasks-NNN-<slug>.md` exists, it is the plan of record.
   Amend it by appending or editing tasks; do not regenerate it from scratch.

---

## Phase 1 — Plan (best available model, main context)

When a feature request arrives:

1. **Read existing project knowledge first.** Read `.claude/MEMORY.md` (and
   `.claude/MEMORY.local.md` if present), then scan `specs-flow/decisions/` for decisions
   touching this feature's area. Every standing constraint you find must be honoured by the plan
   and named in its **Standing constraints** section. A plan that contradicts a recorded decision
   is a defect — either follow the decision, or raise the conflict with the user and supersede it
   properly. Never silently plan around it.
2. Assign a **Feature ID** using the format `NNN` (e.g. `001`). Derive the next ID by scanning existing files in `specs-flow/`.
3. Write a plan file at `specs-flow/plans/plan-NNN-<slug>.md` using the template below.
4. Create the log file at `specs-flow/logs/log-NNN-<slug>.md` (Phase 1 block only).
5. Present the plan to the user and **stop**. Do not proceed to spec or code until the user explicitly approves the plan.

**Plan template (`specs-flow/plans/plan-NNN-<slug>.md`):**
```markdown
# NNN — <Feature Title>

## Goal
One paragraph describing what this feature achieves and why.

## Scope
- What is in scope
- What is explicitly out of scope

## Approach
Step-by-step implementation strategy with key architectural decisions called out.

## Standing constraints
Facts from `.claude/MEMORY.md` and existing decision records that this feature must respect,
each with its source. Write "none found" if there are none.

## Files affected
List of files expected to change or be created.

## Open questions
Unresolved questions that need user input before or during implementation.

## Risks & trade-offs
Any significant trade-offs, performance concerns, or reversibility considerations.
```

---

## Phase 2 — Spec (subagent)

After the user approves the plan:

1. Spawn a subagent passing the approved plan file and the spec template. **Do not hardcode a model — pick the cheapest model that can do the job well** (see Model Routing below).
2. The subagent writes the spec at `specs-flow/specs/spec-NNN-<slug>.md`. The slug must match the plan file.
3. Append the Phase 2 block to `specs-flow/logs/log-NNN-<slug>.md`.
4. Present the spec to the user for final review before implementation begins.
5. The spec is the single source of truth for implementation — detailed enough that code agents can execute it without further design decisions.

**Spec template (`specs-flow/specs/spec-NNN-<slug>.md`):**
```markdown
# NNN — <Feature Title> — Spec

> Plan: [specs-flow/plans/plan-NNN-<slug>.md](../plans/plan-NNN-<slug>.md)

## Summary
What will be built, in one paragraph.

## Acceptance criteria
- [ ] AC1 — Criterion 1
- [ ] AC2 — Criterion 2

## Implementation tasks
Ordered, atomic steps an agent can execute one at a time.

1. Task description
   - File: `path/to/file.ts`
   - Change: what to add / modify / delete

## Interface contracts
Types, props, API shapes, or data models that must not deviate.

## Testing requirements
What must be verified (manual steps or automated) before the feature is considered done.

## Decisions deferred to implementation
Minor choices the code agent may make autonomously (naming, formatting, etc.).
```

Give each acceptance criterion a stable ID (`AC1`, `AC2`, …) — tasks and the verify phase
reference these IDs.

---

## Phase 3 — Execute (subagents)

After the spec is approved, **write the task file first, then delegate.** The task file is what
makes this phase resumable — without it, a dropped session loses all execution state.

1. **Write `specs-flow/tasks/tasks-NNN-<slug>.md`** from the spec's implementation tasks, using
   the template below. Every task gets an ID (`T1`, `T2`, …), a status, its dependencies, the
   agent that should run it, the exact files it touches, and which acceptance criteria it serves.
   Do this before spawning anything.
2. Work the task list in dependency order. Independent tasks may run in parallel.
3. **Update task status in the file as you go, never in a batch at the end:**
   - Set `in-progress` **before** spawning the subagent for that task.
   - Set `done` **after** its change is confirmed present on disk.
   - Set `blocked` with a one-line reason the moment a subagent surfaces a blocker.
   A crashed session must be able to tell exactly which tasks landed.
4. For each task, pick the right `subagent_type` (see Subagent Routing below).
5. Each subagent receives the relevant spec section(s), its task entry, exact file paths, and a
   constraint: do not deviate from the spec — surface blockers rather than improvising.
6. **Update the README if necessary** — if the feature adds/changes setup steps, env vars, scripts, public APIs, or user-facing behavior, update `README.md` to match. If nothing user-facing changed, note "not needed" in the log.
7. Append the Phase 3 block to `specs-flow/logs/log-NNN-<slug>.md` listing every subagent spawned (record which agent from `/agents` was used and the model it ran on).
8. When every task is `done` or explicitly `blocked`, proceed to Phase 4. **Do not report the
   feature complete from inside this phase** — completion is Phase 4's call.

**Task template (`specs-flow/tasks/tasks-NNN-<slug>.md`):**
```markdown
# NNN — <Feature Title> — Tasks

> Spec: [specs-flow/specs/spec-NNN-<slug>.md](../specs/spec-NNN-<slug>.md)

Status values: `pending` | `in-progress` | `done` | `blocked`

## T1 — <short task title>
- **Status:** pending
- **Depends on:** none
- **Agent:** general-purpose — model: sonnet
- **Files:** `path/to/file.ts`
- **Change:** what to add / modify / delete
- **Satisfies:** AC1

## T2 — <short task title>
- **Status:** pending
- **Depends on:** T1
- **Agent:** webdeveloper
- **Files:** `path/to/component.tsx`
- **Change:** what to add / modify / delete
- **Satisfies:** AC2, AC3
```

---

## Phase 4 — Verify (independent context)

Execution does not get to mark its own homework. **The context that wrote the code must not be
its only reviewer.**

1. Run `/code-review` over the feature's diff. Treat its findings as input, not gospel — confirm
   each against the spec before acting.
2. **If the feature touched UI**, spawn `ux-visual-reviewer` for a visual and UX pass.
3. Walk the spec's **Acceptance criteria** one at a time. Tick each box in the spec file only
   when it is actually demonstrated — by a test, a command run, or an inspected file. An
   unverifiable criterion is a finding, not a pass.
4. Run the project's test and lint commands if it has them. Report failures verbatim; never
   summarize a failing suite as "mostly passing".
5. Handle findings:
   - Small, in-scope fixes → **append new tasks** (`T<n>`) to the task file and execute them
     via Phase 3's rules, then re-verify.
   - Anything that changes the agreed design → stop and take it back to the user. Record the
     outcome as a decision record.
6. **Sweep this feature's decision records for promotions.** For each decision written during
   Phases 1-4, apply the promotion test in the Decisions section. Present any that pass to the
   user as proposed memory lines and wait for their call. Do not close the feature with an
   unresolved promotion still pending.
7. Append the Phase 4 block to the log.
8. Only now report the feature complete, stating which acceptance criteria passed and naming
   any that remain blocked or unverified.

---

## Decisions

Whenever a significant architectural, UX, or product decision is made — during any phase — record it immediately at `specs-flow/decisions/decision-NNN-<slug>.md`.

**Decision template:**
```markdown
# NNN — <Decision Title>

**Date:** YYYY-MM-DD  
**Status:** Accepted | Superseded by NNN-<other>

## Context
What situation prompted this decision.

## Options considered
1. Option A — pros / cons
2. Option B — pros / cons

## Decision
What was chosen and why.

## Consequences
What becomes easier or harder as a result of this choice.
```

### Decision records vs. project memory

These two stores answer different questions and must not be merged:

| Store | Holds | Read when |
|---|---|---|
| `specs-flow/decisions/` | the immutable **why** — options, trade-offs, consequences, date; scoped to one feature | revisiting that choice |
| `.claude/MEMORY.md` | what is **currently true**, one line per fact | start of every session |

A decision is *projected* into memory, never copied. Flow is **one-way**: decisions → memory.

### Promoting a decision to project memory

Apply this test to each decision record:

> Would this change how an agent works on an **unrelated** future task?

- **Passes** — constrains future code (auth model, data shape, a banned library), changes an
  operational procedure (deploy, env, access), or is a trap that will re-bite.
- **Fails** — it only explains why *this one feature* is shaped the way it is. Leave it in
  `specs-flow/decisions/` and move on. Most decisions fail this test, and that is correct.

**Always ask the user before promoting.** `.claude/MEMORY.md` is loaded at the start of every
session, so every promoted line taxes all future work. Propose the exact line and let the user
approve or decline it — do not promote on your own judgement.

On approval, invoke the `project-memory` skill to write a **pointer line, never a copy of the
body**:

```
- Auth: JWT in httpOnly cookies, never localStorage — see specs-flow/decisions/decision-001-jwt-vs-session.md
```

When a decision is superseded, **edit the existing memory line in place** and update the pointer.
Never append a second, contradicting line — a self-contradicting memory file is worse than none.

---

## Model Routing

Phase 1 (Plan) runs in the **main context** and should use the **best available model** — planning is the highest-leverage step, so don't economize here. For Phases 2 to 4, **do not hardcode a model — choose the cheapest model that can do the task well**:

- **Haiku** — trivial, mechanical, well-specified edits (rename, move, boilerplate, format).
- **Sonnet** — the default for routine spec writing and code execution.
- **Opus** — only when the task is genuinely complex, ambiguous, or architecturally risky.

When a task routes to a named subagent below, that agent's own default model applies unless you override it for cost reasons.

## Subagent Routing

For specialized work, prefer the user's purpose-built subagents over `general-purpose`:

| Task type | `subagent_type` | Notes |
|---|---|---|
| Building UI / React / Next.js / deploying to Vercel | `webdeveloper` | Frontend craft + engineering. |
| UI/UX review of changed surfaces | `ux-visual-reviewer` | Part of Phase 4 whenever UI changed, and on explicit request at any time. |
| Everything else (backend, scripts, config, logic) | `general-purpose` | Pick the cheapest capable model. |

Code review in Phase 4 runs through the `/code-review` skill rather than a subagent.

Keep this list in sync with what's available in `/agents`.

---

## Execution Logs

Every feature maintains a log file at `specs-flow/logs/log-NNN-<slug>.md` that records which model ran each phase. **The log must be written or updated at the start of each phase — not at the end.**

**Log template (`specs-flow/logs/log-NNN-<slug>.md`):**
```markdown
# NNN — <Feature Title> — Execution Log

## Phase 1 — Plan
- **Timestamp:** YYYY-MM-DD HH:MM UTC
- **Model:** best available (main context)
- **Plan file:** specs-flow/plans/plan-NNN-<slug>.md
- **Status:** completed | awaiting-approval

## Phase 2 — Spec
- **Timestamp:** YYYY-MM-DD HH:MM UTC
- **Agent:** <name from /agents, or general-purpose> — model: <chosen> (e.g. haiku | sonnet | opus)
- **Spec file:** specs-flow/specs/spec-NNN-<slug>.md
- **Status:** completed | awaiting-approval

## Phase 3 — Execute
- **Timestamp:** YYYY-MM-DD HH:MM UTC
- **Task file:** specs-flow/tasks/tasks-NNN-<slug>.md
- **Subagents spawned:**
  - `<description>` — task: T1 — agent: <webdeveloper | general-purpose | other /agents name> — model: <chosen>
- **README updated:** yes (<files>) | not needed
- **Status:** completed | in-progress | blocked

## Phase 4 — Verify
- **Timestamp:** YYYY-MM-DD HH:MM UTC
- **Code review:** /code-review — <n> findings, <n> actioned
- **UX review:** ux-visual-reviewer | not applicable (no UI change)
- **Tests / lint:** <command> — pass | fail (<detail>)
- **Acceptance criteria:** <n>/<n> verified — unverified: <AC ids | none>
- **Memory promotions:** <n> proposed, <n> approved | none proposed
- **Status:** completed | in-progress
```

Rules:
- Create the log file when writing the plan (Phase 1). Fill in Phase 1 block only; leave later phases as placeholders.
- Append the Phase 2 block when the spec subagent is spawned; record which agent from `/agents` was used and its model.
- Append the Phase 3 block when execution begins; for each subagent, list its `description`, the task ID it serves, the agent from `/agents` used, and its model. Record whether the README was updated.
- Append the Phase 4 block when verification begins; record review outcomes and the acceptance-criteria tally.
- A phase's status stays `in-progress` until its exit condition is genuinely met — this field is what the resume check reads.
- Use today's date for timestamps.

---

## Feature ID Reference

Scan `specs-flow/` to find the next available `NNN`. Use the same number across all artifact types for the same feature:
- `specs-flow/plans/plan-001-auth.md`
- `specs-flow/specs/spec-001-auth.md`
- `specs-flow/tasks/tasks-001-auth.md`
- `specs-flow/decisions/decision-001-jwt-vs-session.md`
- `specs-flow/logs/log-001-auth.md`
