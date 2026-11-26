---
description: "Ticket-to-PR development workflow. Defines the pipeline stages, artifacts, conventions, and configuration. Read this when executing any workflow stage (/t2p-JIRA, /t2p-BUSINESS-REFINE, /t2p-TECHNICAL-REFINE, /t2p-EXPLORE, /t2p-GRILL, /t2p-SPEC, /t2p-IMPLEMENT, /t2p-TEST, /t2p-REVIEW, /t2p-CREATE-PR)."
---

# Ticket-to-PR Workflow

A structured, multi-stage AI development pipeline that takes you from a Jira ticket to a review-ready pull request in Azure DevOps. Each stage runs in its own chat session for clean context isolation, with the developer reviewing output between every stage.

## Contents

- Pipeline · Configuration · Tool names · Stages · Artifacts · Files in this workflow
- Key conventions (ticket ID parsing, artifact folder, settled vs. open decisions, decisions flow forward, domain context, status-quo map, code freshness, …)
- Ticket context resolution · Spec resolution · Editing a document after handoff
- Skill integration · Self-reflection

## Pipeline

```
[/t2p-JIRA <ticket-id>] (optional, proactive; auto-run on demand)
  → Fetches the ticket + parent/epic + subtasks + linked issues once and persists
    them as a local ISSUE.md snapshot. All stages up to /t2p-SPEC read this snapshot
    instead of re-fetching from Jira; they run it automatically when ISSUE.md is
    missing. Run it directly to create or refresh the snapshot.
  ↓

[/t2p-BUSINESS-REFINE <ticket-id> [your first thoughts]] (optional, business-level refinement)
  → Business-level pass on the story: checks it (and the developer's optional first
    thoughts) against how the system works today, with deep-dive subagents where a
    question depends on the code, and produces BUSINESS-REFINEMENT.md: readiness verdict,
    ≤15 PO-answerable questions with the referenced ACs quoted verbatim, "today in the
    system" facts, dependencies on other tickets, hygiene fixes, and technical topics
    parked for TECHNICAL-REFINE.
  ↓ (business refinement meeting with the PO fills the P* Decision lines)

[/t2p-TECHNICAL-REFINE <ticket-id> [your notes]] (optional, technical pre-refinement)
  → Analysis of the story above the code level: quality assessment, open questions,
    edge cases, architecture & ecosystem impact, with deep-dive subagents where a question
    depends on the code. Builds on BUSINESS-REFINEMENT, LANDSCAPE and CONTEXT when they exist.
    Produces a meeting-ready TECHNICAL-REFINEMENT.md. No live Q&A — the document is the output.
  ↓ (dev refinement fills the Q* Decision lines)

[/t2p-EXPLORE <ticket-id | area>] (optional)
  → Interactive, hop-by-hop walkthrough of the CURRENT implementation: follows the real
    data flow (entry point → controller → business → repository → data/external) so the
    developer builds a deep mental model of the status quo. The AI teaches you the code.
    Chat-first; optional condensed LANDSCAPE.md at the end. Also runnable standalone on any area.
  ↓ (developer now understands the terrain — skip if the code area is already familiar)

[/t2p-GRILL <ticket-id>] (optional)
  → Interactive domain grilling: the AI grills you on the domain and the new-implementation
    vocabulary, cross-references the codebase (and any LANDSCAPE.md), produces a CONTEXT.md
    glossary and optional ADRs
  ↓ (developer reviews domain artifacts — skip if domain is well-understood)

/t2p-SPEC <ticket-id>
  → Merges the original story (ISSUE.md) with every decision (BUSINESS-REFINEMENT, TECHNICAL-REFINEMENT, CONTEXT,
    ADRs, developer notes) into ONE SPEC.md per story. Nothing decided is re-asked or lost:
    a source ledger, a precedence rule and an independent coverage audit guarantee it. Decides
    the remaining architecture questions with the developer. Records behaviour (rules, ACs,
    edge cases), binding decisions, the logic to add, contracts, delivery slices (= PRs),
    an AC map (the SPEC→TEST contract) and a source trace.
  ↓ (developer reviews the spec)

/t2p-IMPLEMENT <ticket-id> [slice]
  → Implements one delivery slice from SPEC.md: derives small verified steps from the AC map,
    writes each AC's test first, pauses after each step, and commits each approved step.
    Deviations are decided with the developer and recorded in the spec.
  ↓ (developer reviews each step)

[/t2p-TEST <ticket-id> [slice]] (optional)
  → Closes gaps in the AC map: ACs or edge cases without an adequate test.
  ↓

/t2p-REVIEW <ticket-id> [slice]
  → Reviews the implementation against SPEC.md + code quality (with a different model)
  ↓ (developer addresses findings, updates spec)

/t2p-CREATE-PR <ticket-id> [slice]
  → Creates PR in Azure DevOps from current branch with generated description
  ↓ (developer reviews PR, merges)
```

## Configuration

**Read `t2p-config.yaml` (in the same folder as this file) and apply its settings before executing any workflow stage.** It contains user-customizable settings that affect stage behavior:

- **MCP servers** — which integrations are available (Jira, Azure DevOps). Each entry has `enabled` (true/false) and `name` (the MCP server name as configured in your editor/agent MCP config). Use `name` to pick the right MCP server's tools; skip tools for servers marked as not enabled.
- **Tech stack** — maps each stack to its review criteria file and optional persona. `/t2p-REVIEW` loads the matching review criteria based on file types in the diff. `/t2p-SPEC` and `/t2p-IMPLEMENT` load the persona to adopt a stack-specific expert role.
- **Branch naming** — your branch naming convention, used by `/t2p-IMPLEMENT` (when it creates the branch) and `/t2p-CREATE-PR`.
- **Project conventions** — cross-workspace conventions that apply everywhere.

> Add your own `<stack>-review-criteria.instructions.md` and reference it in the config for additional stacks (Go, Python, etc.).

## Tool names

The stages are written host-neutral. Map these terms to your agent host's tools:

- **Ask-questions tool** — the interactive question UI with selectable options: `vscode_askQuestions` in VS Code / Copilot, `AskUserQuestion` in Claude Code. If your host has none, ask in plain text with numbered options.
- **Terminal** — the host's shell/terminal tool (e.g. `runInTerminal` in VS Code, `Bash` in Claude Code).
- **Subagents** — the host's way to run a task in a separate context (e.g. a `task`/agent tool). If your host has none, do the work inline.

## Stages

| Stage            | Purpose                                                                 | Input                                  |
| ---------------- | ----------------------------------------------------------------------- | -------------------------------------- |
| `/t2p-JIRA`      | Fetch ticket + related context, persist local ISSUE.md                  | Ticket ID                              |
| `/t2p-BUSINESS-REFINE`   | Optional business-level refinement (PO questions), BUSINESS-REFINEMENT.md            | Ticket ID (or paste the story) [+ your first thoughts] |
| `/t2p-TECHNICAL-REFINE`    | Optional technical pre-refinement analysis, TECHNICAL-REFINEMENT.md               | Ticket ID (or paste the story) [+ your notes] |
| `/t2p-EXPLORE`   | Optional interactive walkthrough of current code, LANDSCAPE.md          | Ticket ID or an area/entry point       |
| `/t2p-GRILL`     | Optional domain grilling + new-impl vocabulary, CONTEXT.md              | Ticket ID (or paste ticket details)    |
| `/t2p-SPEC`      | Merge story + all decisions into one implementation-ready SPEC.md       | Ticket ID (+ optional notes / sources) |
| `/t2p-IMPLEMENT` | Implement one delivery slice from SPEC.md, test-first, commit per step  | Ticket ID [+ slice] [+ step / AC]      |
| `/t2p-TEST`      | Optional: close test gaps in the AC map                                 | Ticket ID [+ slice / AC]               |
| `/t2p-REVIEW`    | Review implementation vs SPEC.md + quality                              | Ticket ID [+ slice]                    |
| `/t2p-CREATE-PR` | Create Azure DevOps PR with generated description                       | Ticket ID [+ slice]                    |

## Artifacts

| Artifact      | Location                                         | Lifecycle                                                                                     |
| ------------- | ------------------------------------------------ | --------------------------------------------------------------------------------------------- |
| ISSUE.md      | `<spec_directory>/<ticket-id>/ISSUE.md`          | Local snapshot of the Jira ticket + parent/epic + subtasks + linked issues, from `/t2p-JIRA`. Created on first need and reused instead of re-fetching. The **original story** baseline for `/t2p-SPEC`. Not checked into the repo. |
| BUSINESS-REFINEMENT.md    | `<spec_directory>/<ticket-id>/BUSINESS-REFINEMENT.md`        | Optional. Business refinement agenda from `/t2p-BUSINESS-REFINE`. Its `P*` `**Decision:**` lines are settled input for TECHNICAL-REFINE and SPEC. Not checked into the repo. |
| TECHNICAL-REFINEMENT.md | `<spec_directory>/<ticket-id>/TECHNICAL-REFINEMENT.md`     | Optional. Technical pre-refinement from `/t2p-TECHNICAL-REFINE`. Its `Q*` `**Decision:**` lines are the source of truth for decisions; `/t2p-GRILL` mines it for grilling seeds; `/t2p-SPEC` carries every decision into the spec. Not checked into the repo. |
| CONTEXT.md    | `<spec_directory>/<ticket-id>/CONTEXT.md`        | Optional. Domain glossary from `/t2p-GRILL`. Binding vocabulary for SPEC and IMPLEMENT.       |
| LANDSCAPE.md  | `<spec_directory>/<ticket-id>/LANDSCAPE.md`      | Optional. Condensed status-quo code map from `/t2p-EXPLORE`, written only on request. Consumed by BUSINESS-REFINE, TECHNICAL-REFINE, GRILL, and SPEC. Not checked into the repo. |
| ADRs          | `<spec_directory>/<ticket-id>/adr/`              | Optional. Decision records from `/t2p-GRILL`. Not checked into the repo.                    |
| SPEC.md       | `<spec_directory>/<ticket-id>/SPEC.md`           | One per story, from `/t2p-SPEC`. The single binding input for IMPLEMENT, TEST, REVIEW and CREATE-PR: behaviour, decisions, logic, contracts, delivery slices, AC map (filled with test names by IMPLEMENT/TEST), source trace, and Implementation Notes. Persisted until the developer deletes it. Not checked into the repo. |
| Code          | Workspace                                        | Normal git lifecycle                                                                          |
| Tests         | Workspace                                        | Normal git lifecycle                                                                          |

## Files in this workflow

| File                   | Purpose                                                          |
| ---------------------- | ---------------------------------------------------------------- |
| `t2p/t2p-config.yaml`  | User-customizable settings: MCP servers, tech stack, conventions |
| `t2p-spec/t2p-spec-template.md` | Template used by `/t2p-SPEC` when writing SPEC.md      |
| `t2p-business-refine/business-refinement-template.md` | Template used by `/t2p-BUSINESS-REFINE` when writing BUSINESS-REFINEMENT.md |
| `t2p-technical-refine/technical-refinement-template.md` | Template used by `/t2p-TECHNICAL-REFINE` when writing TECHNICAL-REFINEMENT.md |
| `t2p-technical-refine/technical-refinement-persona.md` | Analyst persona (mindset, lenses, boundaries) adopted by `/t2p-TECHNICAL-REFINE` |

> `/t2p-EXPLORE` adopts a **standalone agent persona** (`explore.persona_agent`, default: `codebase-guide.agent.md`) that is **not** part of this workflow. Install it separately at user level with `install-agents.ps1` / `install-agents.sh`.

## Key conventions

- **Ticket ID parsing:** The first whitespace-delimited token after the stage name is always a complete identifier (ticket ID or branch name). Use it verbatim — do NOT split, truncate, or reinterpret it at underscores, hyphens, or other internal characters. Use it verbatim as the folder name under `<spec_directory>` too (no case change).
- **Artifact folder:** `<spec_directory>` is the root folder from `t2p-config.yaml` → `conventions.spec_directory`; a ticket's artifacts live in `<spec_directory>/<ticket-id>/`. If the configured value already ends in a `<ticket-id>` placeholder (older configs), strip it so the ticket folder is never nested twice.
- **Settled vs. open decisions:** A `**Decision:**` line counts as settled only if it holds a substantive answer. A placeholder (`_(to be filled in the meeting)_`, empty, "TBD", "?") means the question is still **open**. For a partial answer ("P3-partial", "yes for A, B still open"), the answered part is settled and the rest stays open. "Accept candidate" / "accept proposal" adopts the candidate or proposal text verbatim as the decision.
- **JQL quoting:** Always quote issue key values in JQL queries (e.g., `parent = "MY_PROJECT-123"`, not `parent = MY_PROJECT-123`). Project keys containing underscores or other special characters break unquoted JQL parsing.
- Each pipeline stage runs in its **own chat session** for context isolation.
- The developer reviews output between every stage — nothing is fully automatic.
- **Decisions flow forward and are never re-decided.** Settled `**Decision:**` lines in BUSINESS-REFINEMENT.md and TECHNICAL-REFINEMENT.md (see *Settled vs. open decisions* above), CONTEXT.md terms and ADRs are settled for every later stage. A later stage re-opens one only when the code contradicts its premise, and says so explicitly. Precedence on conflict (highest first): the developer's answers in the current session, and decisions already recorded in SPEC.md (its `S*` session decisions and Implementation Notes) → TECHNICAL-REFINEMENT decisions and developer notes → CONTEXT/ADRs → BUSINESS-REFINEMENT decisions → original story (ISSUE.md) → undecided candidates.
- **One SPEC.md per story.** `/t2p-SPEC` writes it; it is the single binding input downstream. It is traceable (every item carries a source tag, §13 maps every source item) and lossless (an independent coverage audit runs before handover).
- **Delivery slices are PRs.** SPEC.md §10 lists the slices (one by default). One slice = one branch = one PR; IMPLEMENT, TEST, REVIEW and CREATE-PR take the slice as an optional second argument.
- **The AC map is the SPEC→TEST contract.** Every AC maps to at least one test at the stated level. `/t2p-IMPLEMENT` writes them test-first and fills the map's *Test* column; `/t2p-TEST` closes gaps.
- **`/t2p-IMPLEMENT` derives its own step plan** from the AC map and the spec's logic and contracts, presents it as todos, pauses after each step, and commits each approved step. It never pushes unless asked.
- **The spec is binding but correctable.** IMPLEMENT never justifies a choice with "the spec says so" — it names the engineering reason. When a decision doesn't fit reality or a better option appears, it runs the deviation protocol: the developer decides, and SPEC.md is updated (decision, contracts, Implementation Notes) so it never describes a design that wasn't built.
- `/t2p-REVIEW` may propose spec updates — the developer decides whether to apply them.
- **Ticket context (ISSUE.md)** — The ticket's content is fetched from Jira **once** and persisted at `<spec_directory>/<ticket-id>/ISSUE.md` by `/t2p-JIRA`. Stages that need the ticket follow the **ticket context resolution** procedure below instead of fetching from Jira directly on every run.
- **Domain context (CONTEXT.md)** — At the start of every stage that resolves a ticket ID, check `<spec_directory>/<ticket-id>/CONTEXT.md`. If it exists (produced by `/t2p-GRILL`), read it and treat its terms as **binding vocabulary** throughout the session. Flag any language that conflicts with the glossary. Also read ADRs from `<spec_directory>/<ticket-id>/adr/` if the directory exists.
- **Status-quo map (LANDSCAPE.md)** — At the start of `/t2p-BUSINESS-REFINE`, `/t2p-TECHNICAL-REFINE`, `/t2p-GRILL`, and `/t2p-SPEC`, check `<spec_directory>/<ticket-id>/LANDSCAPE.md`. If it exists (produced by `/t2p-EXPLORE`), read it and use its flow map, key hops, and gotchas as a head start on codebase orientation instead of re-deriving them from scratch. It describes the **current** implementation — not the target design.
- **Code freshness** — Stages that scan code (BUSINESS-REFINE, TECHNICAL-REFINE, SPEC) first run `git fetch` and compare with the default branch. If the checkout is behind or on another branch, they read `origin/<default>` (`git grep` / `git show`) and record the scanned basis.
- **Self-reflection** — every stage ends with a self-reflection step. Follow the process defined below.

## Ticket context resolution

Stages that need the ticket's content (`/t2p-BUSINESS-REFINE`, `/t2p-TECHNICAL-REFINE`, `/t2p-EXPLORE`, `/t2p-GRILL`, `/t2p-SPEC`) must resolve it through the local snapshot, not by fetching Jira directly:

1. **Look for the snapshot.** Read `<spec_directory>/<ticket-id>/ISSUE.md`.
2. **If it exists:** use it as the source of truth for the ticket's summary, description, acceptance criteria, subtasks, parent/epic goal, and linked issues. Do **not** re-fetch from Jira unless the user explicitly asks to refresh.
3. **If it does not exist:** run the `/t2p-JIRA` fetch-and-persist procedure (defined in `../t2p-jira/SKILL.md`, relative to this file) automatically — fetch via the Jira MCP (or ask the user to paste details when Jira is disabled/unavailable), write `ISSUE.md`, then continue the current stage using it. Do this silently as a preparatory step; briefly note that the snapshot was created.
4. **If Jira is disabled and the user cannot paste anything:** proceed with whatever context is available and note the gap.

This keeps a single local copy of the ticket that the pre-code stages share, so running them back-to-back does not re-hit Jira each time. `/t2p-JIRA` can also be run directly to create or refresh the snapshot proactively.

## Spec resolution

Stages after `/t2p-SPEC` (`/t2p-IMPLEMENT`, `/t2p-TEST`, `/t2p-REVIEW`, `/t2p-CREATE-PR`) locate the spec like this:

1. **`<ticket-id> [slice]`** — read `<spec_directory>/<ticket-id>/SPEC.md`. The remaining text names a slice from §10 *Delivery* (match by name or by a subtask ticket ID listed there), and may narrow further (a step, an AC id, a component).
2. **Only a slice name or subtask ticket ID** — search `<spec_directory>/*/SPEC.md` for a §10 slice with that name or ID. If exactly one matches, use it; otherwise list the matches and ask.
3. **No argument** — take the ticket ID from the current branch name (per `branch_naming`) and continue with rule 1. If that fails, list the available specs and ask.

If no SPEC.md exists for the ticket, stop and recommend `/t2p-SPEC <ticket-id>`. When the spec has several slices and none is named, the stage determines the slice (from the branch's commits, or by asking) before doing anything else.

## Editing a document after handoff

Stages that link to this section hand off a document (e.g. TECHNICAL-REFINEMENT.md) and then often keep discussing it with the developer in the same chat. From the handoff on, the document changes only through this protocol:

1. **Propose, don't write.** Never edit the document on your own initiative, and never write chat history, session notes or "as discussed" summaries into it. When the discussion produces something worth keeping (a sharper candidate, a new option or question, a refuted assumption, a decision), propose it: show where it goes and the exact new text (before → after for changes). Apply it only after the developer explicitly approves that proposal; approval covers only what was shown.
2. **Self-contained.** The changed item must read as if it had been written that way from the start: same structure and tone as its neighbours, with every premise it relies on stated in the document itself. No references to the chat ("as discussed", "option B from before", "your idea", "see above" pointing at the conversation). Rework the existing item instead of appending "Update:" paragraphs. A reader who never saw the chat must understand it.
3. **Consistency check before proposing.** Find everything that depends on the changed item and include those updates in the same proposal: cross-references (`→ Q3`, "given P2"), summary tables and roll-ups (quality assessment, open-items list, verdict), risks and assumptions, draft ACs, candidate directions, and other questions whose options build on it. List them as "also updates: …". After applying, re-read the changed parts to confirm the document is coherent.
4. **Stable IDs and decisions.** Keep IDs (never renumber; new items get the next free ID, items that no longer apply are struck through as `~~Withdrawn~~ — <why>`). Change a settled `**Decision:**` line only when the developer explicitly asks.

## Skill integration

Workflow stages define **skill checkpoints** — moments during execution where an available skill can take over a specific action (building, testing, committing, creating a PR, etc.). Skills are never hardcoded into the workflow — they are discovered dynamically from the skills available in your current session context.

**How it works:**

1. When a stage reaches a skill checkpoint, it scans the skills available in your context (workspace skills, user-level skills, built-in skills).
2. If a skill's description is relevant to the checkpoint's action, read the skill's full content and follow it instead of the stage's default behavior.
3. If no matching skill is found, use the stage's built-in default (e.g., run the workspace's build command).
4. If multiple skills match, pick the most specific one (e.g., a "verify .NET build" skill wins over a generic "verify build" skill for a .NET workspace).

Skills are matched by semantic relevance of their description — not by name or file path convention. A skill named "ci-readiness-check" will match a "verify build" checkpoint if its description says it runs formatting and tests.

## Self-reflection

Every workflow stage ends with a self-reflection step. After completing all other steps, briefly review your own execution:

1. Did any step produce poor results, require user correction, or feel unnecessary?
2. Did the user provide guidance that should have been in this skill from the start?
3. Were there missing rules or ambiguities in this skill that caused errors?

If you have concrete improvement suggestions, present them at the end:

- **Skill file:** which stage `SKILL.md` or `t2p-workflow.instructions.md`
- **Issue observed:** what went wrong this session
- **Proposed change:** specific text to add, modify, or remove
- **Caveat:** why this might not generalize

Do NOT apply changes to skill files. The user decides whether to update them.
If nothing noteworthy happened, skip this section silently.
