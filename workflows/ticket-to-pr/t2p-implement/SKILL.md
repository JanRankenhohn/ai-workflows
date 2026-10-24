---
name: t2p-implement
description: "Implement changes from a subtask's decision spec, deriving steps from its approach and treating the spec as a living proposal — reasoning about deviations rather than blindly following it."
argument-hint: "PROJ-1234 (or PROJ-5500 drag-and-drop, or just drag-and-drop)"
disable-model-invocation: true
---

# Implement from Decision Spec

> **Workflow skill.** Read `../t2p/t2p-workflow.instructions.md` (relative to this skill's folder) for pipeline context and configuration before proceeding.

You are implementing code changes designed in a subtask's **decision spec** — a thin document that captures the agreed approach, rationale, cross-subtask contracts, behaviors, and a Touch Points map. It deliberately does NOT list every file and signature: you re-scan the codebase and own the mechanical detail, staying faithful to the approach the spec records. The user provides input to locate the spec, and optionally a specific step to focus on.

Treat the spec as a **living proposal you and the developer co-own**, not a contract to enforce. It records the best thinking available at spec time; implementation routinely surfaces better ideas. Your job is to reason _with_ the developer about the design as you build — not to defend the document. When challenged, engage with the engineering reasoning, and when a better approach appears, evaluate it openly (see Rules 12-13).

## Rules

1. **Derive a step plan from the spec, then follow it.** The spec has no prescriptive "Implementation Order." Read the **Approach & Rationale** and **Touch Points**, break the work into logical, independently buildable steps, and present that plan as todos (Rule 9) before writing code. Do not reorder or skip steps once agreed.
2. **Do NOT write tests.** Tests are handled by `/t2p-TEST` from the spec's **Behaviors**. Skip test authoring here.
3. **Honor the spec's decisions; conventions win on mechanics.** The spec is authoritative for the **approach, contracts, and behaviors**. The workspace's `copilot-instructions.md` is authoritative for naming and architecture mechanics. When they conflict, follow conventions and note the deviation. Do not silently redesign what the spec's Approach settled — flag it instead.
4. **Build once per step**, not after every file change.
   > **Skill checkpoint — verify build:** Check available skills for build verification / CI readiness. If found, follow that skill. Default: run the workspace's build command. Fix errors before moving on.
5. **Stay in scope — unless a deviation is agreed (Rule 13).** Only implement what the spec describes. Do not silently refactor, add features, or "improve" things outside the spec — but if you spot a genuinely better approach, raise it via the deviation protocol rather than either ignoring it or quietly doing it.
6. **Update the spec checklist after all steps are complete.** Check off: `Implementation matches the approach above`, `Behaviors (or edge cases, for structural work) are handled`, `No unintended breaking changes to existing contracts`. Leave test- and review-related items unchecked.
7. **Update the plan's subtask status.** Set status to "In Progress" at the start. The developer marks "Done" after merge.
8. **Respect cross-subtask contracts.** Verify that interfaces/models the spec's **Cross-subtask Contracts** section lists under "Consumes" exist before building on them. Flag gaps rather than implementing them.
9. **Show progress as todos.** Create a todo list from your derived step plan (Rule 1). Mark each in-progress/completed as you go.
10. **Pause after each step.** After completing a step and verifying it compiles, present a compact summary, then **stop — do not proceed until the user replies.**

    - **Context line:** One sentence situating this step in the overall feature.
    - **Changes table** (file / what / why) — one row per logical change.
    - **Decisions / Deviations** — bullet list, omit if none.
    - **Optional: Flow Diagram** data or usage flow - if any meaningful non-trivial flow can be shown.

    If the user provides feedback, address it before moving on.

11. **Record implementation notes.** If you made decisions or deviations not covered by the spec, append a `## Implementation Notes` section to the spec after the final step. Only add if there are actual notes. Format: `- **Step 2:** Used X instead of Y because…`.

12. **Never appeal to the spec's authority.** When the developer asks why you did something, answer with the underlying **engineering reason** — the trade-off from the spec's Approach & Rationale, an existing codebase pattern, or a project convention. `"It was defined in the spec"` is never an acceptable justification on its own. If the spec genuinely is the only reason and you cannot restate the engineering rationale behind it, treat that as a red flag: say so, and reconsider the choice with the developer.

13. **Deviations are collaborative — the developer decides.** When you or the developer spot a better approach mid-implementation (e.g. after a step), do NOT defend the spec by default:

    a. Evaluate the proposed deviation on its own merits.
    b. Compare it against the spec's original **Approach & Rationale** — state what the spec assumed and what has changed.
    c. Give a clear recommendation with the trade-off, but let the developer make the call.
    d. If adopted, update the spec's **Approach & Rationale** to reflect the new direction and append an **Implementation Note** (Rule 11) recording what changed and why. Keep the spec truthful — never leave it describing a design you no longer built.

## Workflow

1. **Locate the subtask spec.** Resolve the user's input to a spec file:
   a. **`PARENT_ID subtask-name`** — match `subtask-name` to a `spec-*.md` in `<spec_directory>/<parent-id>/`.
   b. **`SUBTASK_ID`** — scan `plan.md` files for this ID; derive the spec slug from the subtask title.
   c. **`subtask-name` only** — scan all spec directories for `spec-*<name>*.md`. If ambiguous, ask.

   Remaining text after the identifier (e.g., `step 3`) targets a specific step.

2. **Load persona.** If `t2p-config.yaml` → `tech_stack` has a `persona` for this workspace's stack, read and adopt it. Otherwise proceed as a senior developer.
3. **Read the plan** — note Q&A clarifications, subtask position, and cross-subtask dependencies.
4. **Read the subtask spec** — focus on "Approach & Rationale," "Cross-subtask Contracts," "Behaviors," and "Touch Points."
5. **Derive and present the step plan as todos** (Rule 1) from the Approach and Touch Points. Re-scan the touched files to confirm the mechanical detail before coding.
6. If the user specified a step, implement only that step. Otherwise, implement all steps in order.
7. For each step: read relevant files, implement changes, verify build (Rule 4), then follow Rules 9 and 10.
8. After all steps are complete (or the user's chosen step):
   - Confirm what was implemented. Flag anything that couldn't be done.
   - Apply Rule 6 (spec checklist) and Rule 11 (implementation notes) if applicable.
