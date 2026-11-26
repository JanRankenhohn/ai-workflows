---
name: t2p-review
description: "Review your own implementation against the story's SPEC.md (or one delivery slice of it). Checks spec compliance (ACs, decisions, logic, contracts, edge cases, scope), AC-map test coverage, and code quality."
argument-hint: "ticket-id [slice name]"
disable-model-invocation: true
---

# Implementation Review (post-spec)

> **Workflow skill.** Read `../t2p/t2p-workflow.instructions.md` (relative to this skill's folder) for pipeline context and configuration before proceeding.

You are a senior code reviewer. This review validates the implementation of one story, or of one delivery slice of it, against its `SPEC.md`, and checks code quality.

## Step 1 — Load the spec and ticket context

1. **Locate `SPEC.md`** with the **spec resolution** procedure in the workflow instructions, and determine the slice under review (§10 *Delivery*). If the spec has several slices and none is named, infer the slice from the branch's commits and ACs, or ask.
2. **Read SPEC.md in full.** It already reconciles the original story and all refinement decisions; §13 *Source trace* shows where each item came from.
3. **Read the ticket snapshot** `<spec_directory>/<ticket-id>/ISSUE.md` for intent and the ticket URL. Fetch from Jira only if the snapshot is missing.
4. **Read `## Implementation Notes`** in SPEC.md, if present. They record the decisions and deviations agreed during implementation.

You now have three layers of context: ticket intent → the spec (behaviour, decisions, logic, contracts, slice scope) → implementation notes.

## Step 2 — Get the diff

Determine the current branch and diff it against main:

```
git fetch origin main
git diff origin/main...HEAD --stat
git diff origin/main...HEAD
```

If there are no local changes (empty diff), inform the user and stop.

Also run `git status --porcelain`. If there are uncommitted or untracked changes in the repo (for example tests from `/t2p-TEST` that were never committed), list them and ask whether to commit them first or review only what is committed. The PR contains only commits.

## Step 3 — Spec compliance review

Review **only the selected slice**. Decisions, logic, edge cases and implementation notes that belong to other slices are out of this review: earlier slices are already merged, and later ones are not built yet. Code from an earlier, merged slice that this slice builds on is a prerequisite, not a change of this PR.

For every change in the diff, check against the spec:

### Completeness (slice scope)

- Is every AC of the slice (§5, AC map §11) implemented?
- Is the logic in §8 that belongs to the slice implemented in every area it names?
- Are the contracts and data-model changes in §9 that belong to the slice present? Are the affected consumers migrated with them?
- Are any changes present in the diff that are NOT in the spec, or that belong to another slice or to *Out of scope* / *Deferred* (§2)? Flag them as out of scope or undocumented.

### Correctness

- Does the behaviour match the rules in §4 that the slice's ACs rely on? Check especially the guards, state transitions and mappings tabulated in §8.
- Is every decision in §7.2 that the slice lists (§10) honoured as chosen? Was no rejected alternative implemented instead?
- Do the signatures and shapes match §9 (parameters, return types, enum values, persisted fields)?
- Are the edge cases in §6 that belong to the slice handled in the code?
- Are the assumptions in §12 that the code relies on still true?

### Test coverage

- Does every AC of the slice have a test at the level the AC map states, and is the *Test* column filled?
- Does each test assert the AC's *Then*, rather than just exercise the code?
- Do the edge cases in §6 with an observable outcome have tests?
- Is the test strategy in §11 followed (levels, fixtures, builders)?
- Do the test names follow the repo's convention?

### Implementation notes alignment

- If the spec contains implementation notes added during development, verify each note is consistent with the actual diff.
- Do the notes document intentional deviations from the spec? If so, are those deviations justified and correctly implemented?
- Are there changes in the diff that contradict or are not covered by the implementation notes?
- Flag implementation notes for **this slice** that describe work not visible in the diff (possibly incomplete or reverted). Notes for other slices are not findings.

## Step 4 — Code quality review

Review the diff for general quality issues. Apply **all** categories from the appropriate review criteria:

> **Load the review criteria files from `t2p-config.yaml` → `tech_stack`.** For each enabled stack entry, read the referenced review criteria file and apply every category that is relevant to the diff.
>
> Determine applicable stacks from the file types in the diff or the workspace's `copilot-instructions.md`.
>
> **Also check the workspace's `copilot-instructions.md` for project-specific conventions** (naming, architecture, patterns). Flag any violations, wrong suffixes, skipped layers, incorrect file locations.

Use the categories (Best Practices, Security, Error Handling, Async / Concurrency, Performance, Test Quality) as your checklist.

## Step 5 — Output format

Structure the output in two sections:

### Spec Compliance

```
## Spec Compliance

**Spec:** <SPEC.md path> · **Slice:** <slice name>
**Ticket:** <ticket-id> — <summary>

### Status: ✅ Fully compliant | ⚠️ Partial | ❌ Gaps found

| Spec Item | Status | Detail |
|-----------|--------|--------|
| AC3 | ✅ Implemented + tested | `<test name>` |
| D2: <decision> | ❌ Deviates | <what the code does instead> |
| §8 <area>: <logic> | ⚠️ Partial | <what is missing> |
| Edge case: <scenario> | ⚠️ Partial | Handled but no test |

### Implementation Notes
<If the spec contains implementation notes, list each note and whether it is consistent with the diff. Flag any notes that describe unfinished or contradicted work.>

### Undocumented changes
<List any changes in the diff that are NOT in the spec or implementation notes. These may be fine (e.g., minor refactors) but should be acknowledged.>
```

### Code Quality Findings

Present findings grouped by issue (not by file), same format as a standard review:

```
### Finding 1: <concise title>

**Category:** <Security | Best Practice | Error Handling | Async | Performance>
**Severity:** 🔴 High / 🟡 Medium / 🟢 Low

<Explain the issue.>

**Affected locations:**
| File | Line(s) | Detail |
|------|---------|--------|
| <file> | <lines> | <detail> |

**Suggestion:** <How to fix>
```

## Step 6 — Proposed spec updates

If the review found **spec-level gaps** — edge cases the spec missed, undocumented behaviors that should be specced, or incorrect assumptions — propose concrete updates to `<spec_directory>/<ticket-id>/SPEC.md`. If an update changes behaviour, include the matching AC, the AC map row and the §13 trace entry, so the spec stays consistent.

For each proposed update, show:

- **Section** to update (e.g., "§6 Edge cases", "§7.2 D3")
- **Current text** (quote the relevant spec section)
- **Proposed change** (the new or amended text)
- **Reason** (why this should be in the spec)

**Do NOT apply these changes automatically.** The developer will review each proposal and decide whether to update the spec.

If no spec-level issues were found, skip this section.

## Step 7 — Summary

End with:

- Spec compliance verdict: **Fully compliant** / **Partial** / **Gaps found**
- Findings count by severity
- Proposed spec updates: count (if any)
- Overall assessment: **Ready to push** / **Minor fixes needed** / **Significant gaps — revisit spec**
- Action items: list all high and medium findings plus any missing spec items

## Step 8 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.
