---
description: "Ticket-to-PR development workflow. Defines the pipeline stages, artifacts, conventions, and configuration. Read this when executing any workflow prompt (/t2p-JIRA, /t2p-REFINE, /t2p-EXPLORE, /t2p-GRILL, /t2p-PLAN, /t2p-SPEC, /t2p-IMPLEMENT, /t2p-TEST, /t2p-REVIEW, /t2p-CREATE-PR)."
---

# Ticket-to-PR Workflow

A structured, multi-stage AI development pipeline that takes you from a Jira ticket to a review-ready pull request in Azure DevOps. Each stage runs in its own chat session for clean context isolation, with the developer reviewing output between every stage.

## Pipeline

```
[/t2p-JIRA <ticket-id>] (optional, proactive; auto-run on demand)
  → Fetches the ticket + parent/epic + subtasks + linked issues once and persists
    them as a local ISSUE.md snapshot. /t2p-REFINE, /t2p-EXPLORE, /t2p-GRILL, and /t2p-PLAN read
    this snapshot instead of re-fetching from Jira; they run it automatically when
    ISSUE.md is missing. Run it directly to create or refresh the snapshot.
  ↓

[/t2p-REFINE <ticket-id>] (optional, pre-refinement)
  → Pre-refinement analysis of a still-fuzzy story, above the code level: quality
    assessment, open questions, edge cases, architecture & ecosystem impact.
    Produces a meeting-ready REFINEMENT.md. No live Q&A — the document is the output.
  ↓ (developer runs a refinement meeting using REFINEMENT.md, updates the ticket)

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

/t2p-PLAN <ticket-id>
  → Analyzes ticket, Q&A to refine it, groups subtasks into PR-sized chunks, outputs plan
  ↓ (developer answers Q&A, reviews plan)

/t2p-SPEC <ticket-id> <subtask-name>
  → Interactive design walkthrough for one subtask: proposes the target design hop-by-hop in chat,
    the developer reacts, then captures the agreed design as a THIN decision-spec (approach + why,
    contracts, behaviors, edge cases, touch points) at <spec_directory>/<ticket-id>/spec-<subtask>.md.
    Classifies the subtask Behavioral vs Structural; behavioral ones get Given/When/Then behaviors
    that become the SPEC→TEST contract. Not an exhaustive file/signature listing.
  ↓ (developer reviews spec — repeat for each subtask)

/t2p-IMPLEMENT <ticket-id> <subtask-name>
  → Implements from the subtask's decision spec — derives its own step plan from the spec's Approach
    and Touch Points, shows it as todos, pauses after each step with a summary of changes.
    User reviews and says "continue". Appends Implementation Notes to the spec if decisions/deviations occurred.
  ↓ (developer reviews implementation)

/t2p-TEST <ticket-id> <subtask-name>
  → Generates tests from the subtask spec's Behaviors — each Bn maps to at least one test.
    Structural subtasks (no behaviors) fall back to build + existing-suite-green.
  ↓ (developer reviews tests)

/t2p-REVIEW <ticket-id> <subtask-name>
  → Reviews implementation against subtask spec + code quality (with different model)
  ↓ (developer addresses findings, updates spec)

/t2p-CREATE-PR <ticket-id> <subtask-name>
  → Creates PR in Azure DevOps from current branch with generated description
  ↓ (developer reviews PR, merges)
```

## Configuration

**Read `t2p-config.yaml` (in the same folder as this file) and apply its settings before executing any workflow stage.** It contains user-customizable settings that affect stage behavior:

- **MCP servers** — which integrations are available (Jira, Azure DevOps). Each entry has `enabled` (true/false) and `name` (the MCP server name as configured in your editor/agent MCP config). Use `name` to pick the right MCP server's tools; skip tools for servers marked as not enabled.
- **Refinement persona** — `refinement.persona_agent` names the standalone VS Code agent that `/t2p-REFINE` adopts. The agent is installed separately at user level (not shipped with the workflow) and referenced by name, so it can be swapped freely. Set to `false` to use REFINE's built-in analyst stance.
- **Tech stack** — maps each stack to its review criteria file and optional persona. `/t2p-REVIEW` loads the matching review criteria based on file types in the diff. `/t2p-SPEC` and `/t2p-IMPLEMENT` load the persona to adopt a stack-specific expert role.
- **Branch naming** — your branch naming convention, used by `/t2p-CREATE-PR`.
- **Project conventions** — cross-workspace conventions that apply everywhere.

> Add your own `<stack>-review-criteria.instructions.md` and reference it in the config for additional stacks (Go, Python, etc.).

## Tool names

The stages are written host-neutral. Map these terms to your agent host's tools:

- **Ask-questions tool** — the interactive question UI with selectable options: `vscode_askQuestions` in VS Code / Copilot, `AskUserQuestion` in Claude Code. If your host has none, ask in plain text with numbered options.
- **Terminal** — the host's shell/terminal tool (e.g. `runInTerminal` in VS Code, `Bash` in Claude Code).

## Stages

| Stage            | Purpose                                                 | Input                                            |
| ---------------- | ------------------------------------------------------- | ------------------------------------------------ |
| `/t2p-JIRA`      | Fetch ticket + related context, persist local ISSUE.md  | Parent ticket ID                                 |
| `/t2p-REFINE`    | Optional pre-refinement story analysis, REFINEMENT.md   | Parent ticket ID (or paste ticket details)       |
| `/t2p-EXPLORE`   | Optional interactive walkthrough of current code, LANDSCAPE.md | Parent ticket ID or an area/entry point    |
| `/t2p-GRILL`     | Optional domain grilling + new-impl vocabulary, CONTEXT.md | Parent ticket ID (or paste ticket details)    |
| `/t2p-PLAN`      | Fetch ticket, analyze, Q&A, group subtasks, create plan | Parent ticket ID                                 |
| `/t2p-SPEC`      | Interactive design walkthrough, capture thin decision-spec | Subtask ID, parent + name, or just name          |
| `/t2p-IMPLEMENT` | Implement from subtask decision spec                    | Subtask ID, parent + name, or just name (+ step) |
| `/t2p-TEST`      | Generate tests from subtask spec's Behaviors            | Subtask ID, parent + name, or just name          |
| `/t2p-REVIEW`    | Review implementation vs subtask spec + quality         | Subtask ID, parent + name, or just name          |
| `/t2p-CREATE-PR` | Create Azure DevOps PR with generated description       | Subtask ID, parent + name, or just name          |

## Artifacts

| Artifact      | Location                                         | Lifecycle                                                                                     |
| ------------- | ------------------------------------------------ | --------------------------------------------------------------------------------------------- |
| ISSUE.md      | `<spec_directory>/<ticket-id>/ISSUE.md`          | Local snapshot of the Jira ticket + parent/epic + subtasks + linked issues, from `/t2p-JIRA`. Created on first need and reused by REFINE, EXPLORE, GRILL, and PLAN instead of re-fetching. Not checked into the repo. |
| REFINEMENT.md | `<spec_directory>/<ticket-id>/REFINEMENT.md`     | Optional. Pre-refinement analysis from `/t2p-REFINE`. Input to a refinement meeting; `/t2p-GRILL` mines it for grilling seeds and `/t2p-PLAN` filters out its open questions. Not checked into the repo. |
| CONTEXT.md    | `<spec_directory>/<ticket-id>/CONTEXT.md`        | Optional. Domain glossary from `/t2p-GRILL`. Consumed by PLAN and SPEC.                     |
| LANDSCAPE.md  | `<spec_directory>/<ticket-id>/LANDSCAPE.md`      | Optional. Condensed status-quo code map from `/t2p-EXPLORE`, written only on request. Consumed by GRILL, PLAN, and SPEC. Not checked into the repo. |
| ADRs       | `<spec_directory>/<ticket-id>/adr/`              | Optional. Decision records from `/t2p-GRILL`. Not checked into the repo.                    |
| Plan       | `<spec_directory>/<ticket-id>/plan.md`           | Persisted. Coordination document across subtasks. Not checked into the repo.                  |
| Spec       | `<spec_directory>/<ticket-id>/spec-<subtask>.md` | One per subtask (= one per PR). Thin decision-spec from `/t2p-SPEC` (approach, contracts, behaviors, touch points). Its **Behaviors** block is the SPEC→TEST contract. Persisted until developer deletes. Not checked into the repo. |
| Code       | Workspace                                        | Normal git lifecycle                                                                          |
| Tests      | Workspace                                        | Normal git lifecycle                                                                          |

## Files in this workflow

| File                   | Purpose                                                          |
| ---------------------- | ---------------------------------------------------------------- |
| `t2p/t2p-config.yaml`  | User-customizable settings: MCP servers, tech stack, conventions |
| `t2p-spec/t2p-spec-template.md` | Template used by `/t2p-SPEC` when generating spec documents |

> `/t2p-REFINE` adopts a **standalone agent persona** (`refinement.persona_agent`) that is **not** part of this workflow. Install it separately at user level with `install-agents.ps1` / `install-agents.sh` (default: `refinement-analyst.agent.md`).
>
> `/t2p-EXPLORE` likewise adopts a standalone persona (`explore.persona_agent`, default: `codebase-guide.agent.md`), installed the same way.

## Key conventions

- **Ticket ID parsing:** The first whitespace-delimited token after the prompt name is always a complete identifier (ticket ID, branch name, or subtask name). Use it verbatim — do NOT split, truncate, or reinterpret it at underscores, hyphens, or other internal characters.
- **JQL quoting:** Always quote issue key values in JQL queries (e.g., `parent = "MY_PROJECT-123"`, not `parent = MY_PROJECT-123`). Project keys containing underscores or other special characters break unquoted JQL parsing.
- Each pipeline stage runs in its **own chat session** for context isolation.
- The developer reviews output between every stage — nothing is fully automatic.
- **`/t2p-SPEC` is an interactive design walkthrough**, not a document dump — it designs the change _with_ the developer hop-by-hop, then records only the decisions as a **thin** decision-spec (no exhaustive file/signature listing).
- **`/t2p-SPEC` classifies each subtask Behavioral vs Structural.** Behavioral subtasks get a `Behaviors` (Given/When/Then) block; structural ones (refactor, plumbing, config, migration) do not.
- **Behaviors are the SPEC→TEST contract.** `/t2p-TEST` turns each behavior `Bn` into at least one test. Behaviors are capped at meaningful cases (happy path + key failures/boundaries), not an exhaustive matrix.
- **`/t2p-IMPLEMENT` derives its own step plan** from the spec's Approach and Touch Points (the thin spec has no prescriptive "Implementation Order"), presents it as todos, and owns mechanical detail by re-scanning.
- `/implement` does **not** write tests. `/test` does **not** implement features.
- `/review` may propose spec updates — developer decides whether to apply them.
- Build verification happens **once per Implementation Order step**, not per file change.
- `/implement` **pauses after each step** with a summary — the developer reviews and says "continue."
- `/implement` records decisions/deviations as **Implementation Notes** appended to the spec (only when noteworthy).
- **The spec is a living proposal, not gospel.** `/implement` treats the decision spec as co-owned: it must justify choices with the underlying engineering reason (never "it was in the spec"), and when a better approach surfaces mid-implementation it evaluates the deviation collaboratively, lets the developer decide, and updates the spec's Approach & Rationale + Implementation Notes to stay truthful.
- **Plan tracks subtask status only** — the plan owns cross-subtask coordination (sequencing, dependencies, high-level status). Detailed implementation checklists belong in the subtask spec, not duplicated in the plan. `/implement` updates the plan's subtask status to "In Progress"; the developer updates it to "Done" after merge.
- **Ticket context (ISSUE.md)** — The ticket's content is fetched from Jira **once** and persisted at `<spec_directory>/<ticket-id>/ISSUE.md` by `/t2p-JIRA`. Stages that need the ticket (`/t2p-REFINE`, `/t2p-EXPLORE`, `/t2p-GRILL`, `/t2p-PLAN`) follow the **ticket context resolution** procedure below instead of fetching from Jira directly on every run. This avoids redundant Jira calls when the stages are run back-to-back.
- **Domain context (CONTEXT.md)** — At the start of every stage that resolves a ticket ID, check `<spec_directory>/<ticket-id>/CONTEXT.md`. If it exists (produced by `/t2p-GRILL`), read it and treat its terms as **binding vocabulary** throughout the session. Flag any language that conflicts with the glossary. Also read ADRs from `<spec_directory>/<ticket-id>/adr/` if the directory exists.
- **Status-quo map (LANDSCAPE.md)** — At the start of `/t2p-GRILL`, `/t2p-PLAN`, and `/t2p-SPEC`, check `<spec_directory>/<ticket-id>/LANDSCAPE.md`. If it exists (produced by `/t2p-EXPLORE`), read it and use its flow map, key hops, and gotchas as a head start on codebase orientation instead of re-deriving them from scratch. It describes the **current** implementation — not the target design.
- **Self-reflection** — every prompt ends with a self-reflection step. Follow the process defined below.

## Ticket context resolution

Stages that need the ticket's content (`/t2p-REFINE`, `/t2p-EXPLORE`, `/t2p-GRILL`, `/t2p-PLAN`) must resolve it through the local snapshot, not by fetching Jira directly:

1. **Look for the snapshot.** Read `<spec_directory>/<ticket-id>/ISSUE.md`.
2. **If it exists:** use it as the source of truth for the ticket's summary, description, acceptance criteria, subtasks, parent/epic goal, and linked issues. Do **not** re-fetch from Jira unless the user explicitly asks to refresh.
3. **If it does not exist:** run the `/t2p-JIRA` fetch-and-persist procedure (defined in `../t2p-jira/SKILL.md`, relative to this file) automatically — fetch via the Jira MCP (or ask the user to paste details when Jira is disabled/unavailable), write `ISSUE.md`, then continue the current stage using it. Do this silently as a preparatory step; briefly note that the snapshot was created.
4. **If Jira is disabled and the user cannot paste anything:** proceed with whatever context is available and note the gap.

This keeps a single local copy of the ticket that the pre-code stages share, so running them back-to-back does not re-hit Jira each time. `/t2p-JIRA` can also be run directly to create or refresh the snapshot proactively.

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
