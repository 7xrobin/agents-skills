---
name: scope
description: Product phase of the factory-ai loop, drafts only. The product-lead agent writes or updates docs/product/PRODUCT.md (goal, user flow, epics, draft features with a yes/no "Done when") and open rows in docs/decisions.md, committed on main, then stops for the human (gate G1). No specs here. Trigger: /scope [epic id]
argument-hint: "[epic id, to re-scope one epic]"
---

# /scope

You are the orchestrator. You do not write the features yourself. Work on `main` (if this
checkout is on another branch, use a worktree on `main`).

## 1. Product file

1. `CHARTER.md` must exist and be filled in. If not: stop, "Fill in CHARTER.md first (/factory-init)."
2. Spawn `product-lead` (fresh): "Write or update docs/product/PRODUCT.md. Scope: ${ARGUMENTS:-everything}."
3. Check its draft yourself, read-only:
   - the file is under 200 lines
   - every feature has "What it gives" in plain words, one yes/no "Done when", "After", status `draft`
   - every epic names its screens and its open questions
   - every rule in `CHARTER.md` is covered by some feature
   - a check fails → send product-lead back **once** with the list
4. Commit `docs/product/` and `docs/decisions.md` on `main` as `scope: product`.

## 2. Stop: gate G1

Print the epics with their features and priorities, and the `open` decisions. End with:

"Read `docs/product/PRODUCT.md`. Change anything by editing it or by asking me. When an epic
is right, say 'E<n> is approved', then '/build-epic E<n>'."

Never set `approved` yourself. When the human approves: set the epic and its features to
`approved`, quote the human's words with the date in the file's `## Log`, commit on `main`.
