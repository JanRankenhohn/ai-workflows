---
description: "Fetch a Jira ticket, critically analyze it, run Q&A with the user, then create a plan document with subtask breakdown."
argument-hint: "ticket-id"
agent: "agent"
tools:
  [
    "__JIRA_MCP__/*",
    "edit/editFiles",
    "vscode/askQuestions",
    "search",
    "edit/createFile",
    "execute/runInTerminal",
  ]
---

# Ticket Plan

> **Workflow prompt.** Read `t2p-workflow.instructions.md` for pipeline context and configuration before proceeding.

**In one line:** slice an understood story into PR-sized, independently mergeable chunks and sequence them. REFINE surfaces open questions; GRILL sharpens vocabulary — PLAN does neither, it decomposes.

## Step 1 — Fetch ticket data

Resolve the ticket through the local snapshot, following the **ticket context resolution** procedure in `t2p-workflow.instructions.md`:

- Read `<spec_directory>/<ticket-id>/ISSUE.md` if it exists — it already consolidates the **main ticket**, **parent/epic goal**, **subtasks**, and **linked issues**. Treat it as the ticket source.
- If it does not exist, run the `/t2p-JIRA` fetch-and-persist procedure automatically to create it (fetching via Jira, or asking the user to paste details when Jira is disabled/unavailable), then continue.

If there are no subtasks, proceed with the parent ticket as a single work item.

## Step 2 — Lightweight codebase impact scan

Identify key domain terms from the ticket and subtasks (entity names, service names, endpoint paths, configuration keys). Search the codebase using **file search and grep first**; read targeted sections only when grep matches are insufficient. This scan is for a **file-level change list and blast radius** — not architectural fit (that's `/t2p-REFINE`), not terminology (that's `/t2p-GRILL`), and not implementation detail (that's `/t2p-SPEC`).

**LANDSCAPE.md (if present):** If `<spec_directory>/<ticket-id>/LANDSCAPE.md` exists (from `/t2p-EXPLORE`), read it first and use its flow map, key hops, and gotchas as a head start on the impact scan instead of re-deriving the same ground. It describes the **current** implementation — treat it as orientation, and still grep to confirm the specific files this ticket touches.

Produce a short impact summary (max 15 lines) covering: layers affected, key files likely to change (max 10), and red flags (missing entities, no test coverage, naming mismatches).

If the ticket is non-code work, skip this step and note "No codebase impact."

## Step 3 — Critical analysis (decomposition lens)

Analyze the ticket and subtasks **only for issues that affect how the work is split or sequenced** — general story quality (vague ACs, fuzzy terms, speculative edge cases) is `/t2p-REFINE`'s job, not PLAN's. Focus on:

- Subtasks with empty descriptions or that don't cover the parent's full scope
- Contradictions between parent and subtask descriptions that shift scope boundaries
- Missing subtasks that need their own PR (testing, migration, documentation)
- Dependencies on other teams/services that impose sequencing or blocking
- Risk that should be isolated into its own PR (migrations, API contracts)
- Existing codebase patterns that constrain how the work can be split

**REFINEMENT.md filter:** If `<spec_directory>/<ticket-id>/REFINEMENT.md` exists (from `/t2p-REFINE`), read the whole file and treat each inline `**Decision:**` answer (under the questions in §3–§5) as a resolved decision — do NOT re-raise questions that are answered there. Unanswered questions belong to the refinement meeting, not the plan; surface one here only if it directly blocks decomposition or sequencing.

**CONTEXT.md filter:** Do NOT raise concerns that are already resolved in CONTEXT.md or ADRs. CONTEXT.md decisions override ticket ambiguity — they are the output of the GRILL stage. Only flag genuinely unresolved issues.

## Step 4 — Decomposition

Propose a breakdown into subtasks/PRs. Consider:

- **Natural code boundaries** — layers, files, modules that change together
- **Testability in isolation** — can each subtask be verified independently?
- **Risk isolation** — risky changes (migrations, API contracts) in their own PR
- **The `one_subtask_one_pr` convention** from config
- **Minimum viable split** — could this be one PR? If not, what's the minimum set of PRs where each is independently mergeable and testable?

For small stories with no existing subtasks, the primary value is deciding scope boundaries: what's in this PR vs. deferred to a follow-up ticket.

## Step 5 — Q&A with the user

**Do NOT create the plan document yet.**

Present findings from steps 1-4 as a compact summary:

1. **Ticket overview** — title, type, status, subtask count
2. **Impact summary** — layers, key files, red flags
3. **Proposed breakdown** — subtask/PR structure with brief rationale
4. **Issues found** — only genuinely unresolved concerns (not answered by CONTEXT.md)
5. **Assumptions** — what you'll assume if the user doesn't clarify

Then ask focused questions **using the `vscode_askQuestions` tool** (interactive UI, not plain-text questions). Max 3-4 per batch, with concrete options via the `options` array. Focus questions on:

- **Decomposition choices** — single PR vs. split, what to include/defer
- **Sequencing trade-offs** — which subtask first, blocking dependencies
- **Scope decisions** — what's in/out for this ticket vs. follow-up

Do NOT re-ask questions already answered in CONTEXT.md or ADRs. Wait for answers before proceeding.

## Step 6 — Create the plan document

After Q&A is complete, save the plan to the artifact path defined in the workflow instructions:

```markdown
# Plan: <TICKET-ID> — <Title>

**Ticket:** <ticket-id>
**Type:** <issue type>
**Status:** <status>

## Summary

<2-3 sentences describing what this ticket delivers>

## Clarifications from Q&A

<Numbered list of all Q&A decisions — these are binding for subsequent prompts>

## Subtasks

### 1. <Subtask title>

- **Ticket:** <subtask-id> (if exists)
- **Status:** To Do
- **Scope:** <1-2 sentence description>
- **Dependencies:** <other subtasks this depends on>

### 2. <Next subtask>

...

## Implementation Order

<Recommended order to implement subtasks, with rationale for sequencing>

## Open Issues

<Anything unresolved that the developer should decide before starting>
```
