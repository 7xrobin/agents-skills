---
name: spec-driven-workflow
description: Strict three-phase Plan → Spec → Execute lifecycle for any non-trivial feature, with artifacts under specs-flow/, cost-based model selection, and routing to purpose-built subagents. Use whenever a feature request, enhancement, or sizeable change arrives and the user wants it planned before coding — triggers like "build a feature", "let's plan this", "spec this out", "add X to the app", "implement Y". Do NOT use for trivial one-line fixes, typos, or quick questions.
metadata:
  author: robin
  version: "1.0.0"
---

# Spec-Driven Workflow

Every non-trivial feature follows a strict three-phase lifecycle. **Never write code before the spec is approved.**

All workflow artifacts live under `specs-flow/` (relative to the repo root) with this structure:
```
specs-flow/
  plans/       plan-NNN-<slug>.md
  specs/       spec-NNN-<slug>.md
  decisions/   decision-NNN-<slug>.md
  logs/        log-NNN-<slug>.md
```

If `specs-flow/` does not exist yet, create it on first use.

## Phase 1 — Plan (best available model, main context)

When a feature request arrives:

1. Assign a **Feature ID** using the format `NNN` (e.g. `001`). Derive the next ID by scanning existing files in `specs-flow/`.
2. Write a plan file at `specs-flow/plans/plan-NNN-<slug>.md` using the template below.
3. Create the log file at `specs-flow/logs/log-NNN-<slug>.md` (Phase 1 block only).
4. Present the plan to the user and **stop**. Do not proceed to spec or code until the user explicitly approves the plan.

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
- [ ] Criterion 1
- [ ] Criterion 2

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

---

## Phase 3 — Execute (subagents)

After the spec is approved, delegate code execution to subagents via the `Agent` tool. **Route each task by its nature** (see Subagent Routing below) and **let the model be chosen by cost/benefit** — do not force a model unless the task demands it.

1. Split the spec's implementation tasks into independent units.
2. For each unit, pick the right `subagent_type`:
   - **Frontend / UI / React / Next.js / Vercel work** → `webdeveloper`.
   - **Anything else (backend, scripts, config, plain logic)** → `general-purpose`, choosing the cheapest capable model.
3. Each subagent receives the relevant spec section(s), exact file paths, and a constraint: do not deviate from the spec — surface blockers rather than improvising.
4. Run independent tasks in parallel where possible.
5. **Update the README if necessary** — if the feature adds/changes setup steps, env vars, scripts, public APIs, or user-facing behavior, update `README.md` to match. If nothing user-facing changed, note "not needed" in the log.
6. Append the Phase 3 block to `specs-flow/logs/log-NNN-<slug>.md` listing every subagent spawned (record which agent from `/agents` was used and the model it ran on).
7. Verify against the spec's acceptance criteria before reporting done.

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

---

## Model Routing

Phase 1 (Plan) runs in the **main context** and should use the **best available model** — planning is the highest-leverage step, so don't economize here. For Phases 2 and 3, **do not hardcode a model — choose the cheapest model that can do the task well**:

- **Haiku** — trivial, mechanical, well-specified edits (rename, move, boilerplate, format).
- **Sonnet** — the default for routine spec writing and code execution.
- **Opus** — only when the task is genuinely complex, ambiguous, or architecturally risky.

When a task routes to a named subagent below, that agent's own default model applies unless you override it for cost reasons.

## Subagent Routing

For specialized work, prefer the user's purpose-built subagents over `general-purpose`:

| Task type | `subagent_type` | Notes |
|---|---|---|
| Building UI / React / Next.js / deploying to Vercel | `webdeveloper` | Frontend craft + engineering. |
| Explicit UI/UX review request | `ux-visual-reviewer` | Only when the user specifically asks for a design/UX critique — not part of the auto pipeline. |
| Everything else (backend, scripts, config, logic) | `general-purpose` | Pick the cheapest capable model. |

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
- **Subagents spawned:**
  - `<description>` — agent: <webdeveloper | general-purpose | other /agents name> — model: <chosen>
- **README updated:** yes (<files>) | not needed
- **Status:** completed | in-progress
```

Rules:
- Create the log file when writing the plan (Phase 1). Fill in Phase 1 block only; leave Phases 2–3 as placeholders.
- Append the Phase 2 block when the spec subagent is spawned; record which agent from `/agents` was used and its model.
- Append the Phase 3 block when execution subagents are spawned; for each, list its `description`, the agent from `/agents` used, and its model. Record whether the README was updated.
- Use today's date for timestamps.

---

## Feature ID Reference

Scan `specs-flow/` to find the next available `NNN`. Use the same number across all artifact types for the same feature:
- `specs-flow/plans/plan-001-auth.md`
- `specs-flow/specs/spec-001-auth.md`
- `specs-flow/decisions/decision-001-jwt-vs-session.md`
- `specs-flow/logs/log-001-auth.md`
</content>
</invoke>
