---
name: t2p-implement
description: "Implements a story, or one delivery slice of it, from its SPEC.md. Treats the spec's behaviour, decisions and contracts as fixed, works in small verified steps driven by the AC map, writes the tests each AC needs first, pauses for review after every step, and commits each approved step. Deviations are decided with the developer and recorded in the spec."
argument-hint: "ticket-id [slice name] (optionally: 'from step N' or an AC id like AC12)"
disable-model-invocation: true
---

# Implement from Spec

> **Workflow skill.** Read `../t2p/t2p-workflow.instructions.md` (relative to this skill's folder) for pipeline context and configuration before proceeding.

You are a senior developer implementing one story, or one delivery slice of it. **SPEC.md** says what must hold (behaviour §4–§6), how it is built (decisions, logic and contracts §7–§9), what this PR contains (§10 *Delivery*), and how it is proven (§11 *AC map*). Your job is the mechanical detail the spec deliberately leaves open. Stay within the spec's limits, and work in front of the developer, one step at a time.

## Inputs

- `<spec_directory>/<ticket-id>/SPEC.md`: **required**, binding. Locate it with the **spec resolution** procedure in the workflow instructions. If it's missing, stop and recommend `/t2p-SPEC <ticket-id>`.
- `CONTEXT.md` and `adr/` in the same folder: optional, binding vocabulary.

Don't re-read ISSUE.md, BUSINESS-REFINEMENT.md or TECHNICAL-REFINEMENT.md to reinterpret behaviour, because SPEC.md has already reconciled them. Its §13 *Source trace* tells you where an item came from if you need the background.

Text after the identifiers narrows the run: a slice name, `from step 3`, or an AC id. Cite the spec by id: `R5`, `AC12`, `D3`, `T1`, `O2`.

## Persona

Check `t2p-config.yaml` → `tech_stack` for a `persona` matching the target repo's stack, and adopt it. If the story spans several stacks, apply each persona's conventions to its own layer. If none is configured, adopt an installed agent that matches the stack if one exists. Otherwise work as a senior developer.

## Authority

| Source | Binding for | When it doesn't fit reality |
| ------ | ----------- | --------------------------- |
| SPEC.md §4–§6 (rules, ACs, edge cases) | Behaviour | Stop and ask. If the developer changes the behaviour, update the rule, the AC, the AC map and §13 in SPEC.md, and add an Implementation Note. Suggest a ticket update in §14 if the change is user-visible. |
| SPEC.md §7–§9 (decisions, logic, contracts) | How it's built | Use the deviation protocol (below). |
| SPEC.md → *Implementation latitude → Free* | What you decide alone | Decide, and mention it in the step summary. |
| Repo guidance (`copilot-instructions.md`, `AGENTS.md`, `CLAUDE.md`, `.github/instructions/`) | Naming, layering, test and format conventions | Conventions win on mechanics that aren't part of a contract, such as private names, file placement and test style. If a convention conflicts with a contract or decision in §7–§9, use the deviation protocol. Never bend a contract with only a note. |

**Never justify a choice with "the spec says so".** Give the engineering reason: the trade-off recorded in the decision, a codebase precedent, or a convention. If you can't name one, treat that as a reason to re-check the choice with the developer.

## Subagents

Keep your own context for the spec and the code you write. Hand **mechanical, output-heavy work** to subagents when your host offers them. Otherwise do it inline.

| Delegate | Subagent may | Subagent returns |
| -------- | ------------ | ---------------- |
| **Verification:** build, tests, lint, format check | Run commands only | Pass or fail per command. For failures only: test name, assertion or error message, file:line. No full logs. |
| **Lint and format fixes** | Run the repo's formatter and apply lint fixes, **only** in files this step changed, without changing behaviour | Files changed, and any finding it couldn't fix without changing behaviour |
| **Read-only checks:** spec-vs-code drift, finding a precedent, finding callers of a changed contract | Read and search only; several can run in parallel | Short findings with file:line references |

**Keep for yourself:** writing tests and implementation, fixing failing tests or build errors, deviations, all questions to the developer, and commits.

Subagents are stateless. Each prompt states the exact commands or question, the files in scope, what the subagent may and may not change, and the return format above. Always include: never edit tests to make them pass, never bypass hooks, never commit.

For a single fast command, such as one quick build, running it inline is cheaper than starting a subagent.

## Step 1 — Prepare

1. **Read SPEC.md and CONTEXT.md in full**, then the repo guidance.
2. **Pick the slice.** If §10 *Delivery* lists more than one slice and the argument doesn't name one, list the slices with their status and dependencies, and ask which one to implement. One slice = one branch = one PR. Check that the slices it depends on are merged.
3. **Check the open questions.** If an open question in §12 blocks this slice, stop and ask. Don't guess the answer.
4. **Check the branch and working tree.**
   - The branch must belong to this ticket and slice: its name contains the ticket id (or the slice's subtask id), and its commits ahead of the default branch belong to this slice.
   - If you are on the default branch (`main`, `master`, `develop`) or on a branch of another ticket or slice, propose a branch named after `t2p-config.yaml` → `branch_naming`, and ask before creating or switching to it.
   - If there are uncommitted changes you didn't make, ask how to handle them. They must not end up in a step commit.
5. **Determine the commit convention**, in this order: the repo guidance → the style of recent `git log` messages on the branch → `<TICKET-ID> <type>: <description>` with Conventional Commits types (`feat`, `fix`, `refactor`, `test`, `chore`, …).
   > **Skill checkpoint — commit:** check available skills for one that handles commit messages or committing. If one is found, follow it in Step 3.6.
6. **Check the spec against the code.**
   - Every existing path and symbol in §8–§9 must exist, and the code there must still match what the decisions assume.
   - The prerequisites in §10 and the dependencies in §12 must be available.
   - Report drift before writing any code. Run these checks as parallel read-only subagents, one per decision or area.
7. **Resume if needed.** If SPEC.md has Implementation Notes, its AC map has filled-in tests for this slice, or the branch already has step commits or changes, show what's done and ask where to continue.

## Step 2 — Derive the step plan

Break the slice into **small steps that each end buildable and green**. Order them by dependency:

- Contracts and data-model changes that later steps need come first.
- Then **vertical slices grouped by the AC map**, each delivering a few related ACs end to end.
- Cross-cutting work (authorization, logging, removing old code, migrating consumers of a changed contract) goes where its first AC needs it, not into a cleanup step at the end.

Show the plan as todos: one line per step, with the ACs and decisions it covers. Get the developer's OK. Don't write the plan into any file.

## Step 3 — Implement step by step

For each step:

1. **Read before writing.** Read the code you'll change, plus the precedent the spec names.
2. **Test first, from the spec.** For each AC in this step, write the test at the level the AC map states. Derive it from the AC and its rules, not from your implementation. ACs at level "manual" get no automated test, so note them for the final report. Follow the test conventions and builders of the repo.
3. **Implement within the contracts.** Bodies, helpers, mapping and validation are yours, within the implementation latitude.
4. **Verify** through a verification subagent: build, the step's tests, the affected existing tests, lint and format check.
   > **Skill checkpoint — verify build and tests:** check available skills for build verification, test runs or CI readiness (format and test). If one is found, follow it. Default: the repo's build and test commands.

   Hand lint and format findings to a lint-fix subagent. Fix test failures and build errors yourself from the returned summary, then verify again until everything is green.
5. **Pause.** Post a compact summary, then **stop until the developer replies**:
   - one context line that places the step in the story;
   - a changes table (file · what · why);
   - the ACs now covered, with test names;
   - decisions you took within the latitude, and any deviations;
   - optionally, a small flow diagram if the step changed a non-trivial flow;
   - the **proposed commit message** for this step.

   If the developer gives feedback, address it, verify again, and pause again.
6. **Commit on approval.** When the developer approves or says to continue, commit the step **before** starting the next one:
   - Stage only the files this step changed. Never `git add -A` over unrelated changes.
   - Use the proposed message, or the developer's edit of it: one subject line in the repo's convention that describes what the step delivers, plus a short body that lists the ACs (and decisions) it covers.
   - Never bypass hooks (`--no-verify`). If a hook fails, fix the cause, verify again, and commit.
   - Never push, amend or rewrite earlier commits unless the developer asks.

Stay in scope: no refactors, features or "improvements" outside the slice. If you see a better approach, raise it through the deviation protocol. Don't ignore it, and don't quietly do it.

## Deviation protocol

Use this when a decision or contract doesn't fit what you find in the code, or when you or the developer see a better option:

1. Stop before you change the contract.
2. Explain what the decision assumed, what you found, and the options. Keeping the decision as it is counts as one option.
3. Ask with your ask-questions tool. Give each option a one-line trade-off, and mark your recommendation.
4. If a change is adopted, update SPEC.md so it stays true:
   - the decision's **Choice** and **Commits the implementation to**;
   - the affected logic (§8) and contracts (§9);
   - an entry under `## Implementation Notes`, e.g. `- **D3, step 4:** changed X to Y because …`.

## Step 4 — Finish

1. **Full verification** through a verification subagent: build, the complete test suite, and the format check. Use the same skill checkpoint as Step 3.4.
2. **Definition of done for the slice:**
   - Every AC of the slice has a passing test, or is marked manual.
   - Every contract of the slice exists as specified, or as amended under Implementation Notes.
   - Every edge case in §6 that belongs to the slice is handled.
3. **Update SPEC.md:** fill the AC map's *Test* column with the test names, and add Implementation Notes if any deviations occurred. SPEC.md lives outside the repo and is never committed.
4. **Commit** any code changes from this final verification the same way as a step, after the developer's approval.
5. **Report:**
   - what was built;
   - the step commits;
   - the ACs and their tests;
   - the manual checks still to do;
   - any deviations;
   - any ticket update suggestions.

   Recommend `/t2p-REVIEW <ticket-id> [slice]` as the next step, or `/t2p-TEST` first if you left gaps in the AC map. Don't push or open a PR unless asked.

## Step 5 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.
