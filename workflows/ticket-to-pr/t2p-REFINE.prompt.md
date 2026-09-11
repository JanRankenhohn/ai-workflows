---
description: "Optional pre-refinement analysis. Interrogates a draft story for quality above the code level and produces a meeting-ready REFINEMENT.md of open questions, edge cases, architectural impact, and candidate directions. No live Q&A quiz — the document is the deliverable."
argument-hint: "ticket-id (or paste ticket details)"
agent: "agent"
tools:
  [
    "__JIRA_MCP__/*",
    "read",
    "search",
    "edit/createFile",
    "edit/editFiles",
    "vscode/askQuestions",
  ]
---

# Story Refinement

> **Workflow prompt.** Read `t2p-workflow.instructions.md` for pipeline context and configuration before proceeding.

Pre-refinement analysis for a story that is **not yet ready for development**. This stage runs **before `/t2p-EXPLORE`** — while the story is still fuzzy — to prepare a document that a team can work through in a refinement meeting. It reasons **above the code**: consistency, completeness, ambiguity, edge cases, architecture, and ecosystem dependencies.

**It does not run a live Q&A quiz.** You often cannot answer every point on the spot — that's the point. Open questions are captured **in the document** as a meeting agenda, not fired at you in chat.

**In one line:** for a story too fuzzy to build — surface what's unclear as a meeting agenda. EXPLORE later sharpens vocabulary; PLAN slices the work into PRs.

## Step 0 — Adopt the refinement persona (from config)

Read `refinement.persona_agent` from `t2p-config.yaml`:

- **If it names an agent** (e.g. `refinement-analyst`), load that agent's `.agent.md` — it is installed at user level in the same folder as these workflow prompts (search for `<persona_agent>.agent.md`) — and adopt its persona and mindset for the whole session. The persona is **not** shipped with the workflow; it is referenced by name so you can swap it for your own.
- **If it is `false` or unset**, proceed with the built-in analyst stance: a Business Analyst + Software Architect + critical-thinking sparring partner who reasons above the code, challenges assumptions, thinks in edge cases, and never writes code or mutates the ticket.

Either way, apply these **analysis lenses** throughout: consistency, validity, meaningfulness, completeness, unambiguity, edge cases & failure modes, architecture & impact, and ecosystem & dependencies.

## Step 1 — Gather ticket context

Resolve the ticket through the local snapshot, following the **ticket context resolution** procedure in `t2p-workflow.instructions.md`:

- Read `<spec_directory>/<ticket-id>/ISSUE.md` if it exists — it already consolidates the **main ticket**, **parent/epic goal**, **subtasks**, and **linked issues**. Treat it as the ticket source.
- If it does not exist, run the `/t2p-JIRA` fetch-and-persist procedure automatically to create it (fetching via Jira, or asking the user to paste details when Jira is disabled/unavailable), then continue.

**JQL quoting:** Always quote issue key values in JQL (e.g., `parent = "PROJ-123"`).

**CONTEXT.md:** REFINE normally runs before EXPLORE, so `<spec_directory>/<ticket-id>/CONTEXT.md` usually won't exist. If it does (a re-run, or EXPLORE ran first), read it and treat its terms as binding vocabulary.

## Step 2 — Light context intake (brief, optional)

Before analysis, ask **one small batch** (max 3–4) of broad, high-level questions **using the `vscode_askQuestions` tool** to steer the analysis. Keep them answerable and skippable — this is not the refinement itself. Focus on things the developer plausibly knows:

- **Meeting goal / scope** — what does this refinement need to decide or unblock?
- **Ecosystem** — which external systems, teams, or processes does this story likely touch?
- **Known constraints** — deadlines, hard boundaries, decisions already made elsewhere.

If the user skips a question, do **not** block — record the gap as an open question in the document instead.

## Step 3 — High-level architecture & codebase orientation

Orient yourself at a **systems level**, not implementation level. Search the codebase for the story's key domain terms (entities, services, endpoints, config keys) to understand which components and boundaries are in play and how the story ripples through them.

Scan discipline: search/grep freely; read only what's needed to understand structure and boundaries; **max 5 full file reads**. This scan is for **architectural fit and blast radius** — not terminology (that's `/t2p-EXPLORE`), not a file-level change list (that's `/t2p-PLAN`), and not implementation detail (that's `/t2p-SPEC`).

If Confluence/architecture docs are available and relevant, consult them for ecosystem context.

## Step 4 — Analyze across the lenses

Apply the analysis lenses to the story: **consistency, validity, meaningfulness, completeness, unambiguity, edge cases, architecture & impact, ecosystem & dependencies**. Think deeply about edge cases and failure modes — deliberately invent boundary scenarios and ask how each should behave. For unknowns you can't resolve from the ticket, code, or docs, turn each into an explicit open question rather than guessing.

## Step 5 — Write the REFINEMENT.md document

Produce the deliverable at `<spec_directory>/<ticket-id>/REFINEMENT.md`. **The document is the output — do not conduct the analysis as a chat Q&A.** Structure it so a team can work through it point-by-point in a meeting:

```markdown
# Refinement: <TICKET-ID> — <Title>

**Ticket:** <ticket-id>
**Type / Status:** <issue type> / <status>
**Prepared for:** Refinement meeting
**Generated by:** /t2p-REFINE

## 1. Story summary (as understood)

<Restate the story in your own words and name the underlying user/business goal. Mark clearly where intent is inferred vs. explicitly stated.>

## 2. Story quality assessment

| Lens          | Status (OK / Weak / Missing) | Note                                   |
| ------------- | ---------------------------- | -------------------------------------- |
| Consistency   |                              |                                        |
| Validity      |                              |                                        |
| Meaningfulness|                              |                                        |
| Completeness  |                              |                                        |
| Unambiguity   |                              |                                        |

## 3. Open questions for the meeting

<The heart of the document. Group by theme. For each question: what to decide, why it matters, and a candidate answer / options / hypothesis where possible. Mark who might answer if known.>

## 4. Ambiguities & contradictions

<Specific terms or statements that are unclear, overloaded, or conflict — with a proposed precise meaning to confirm.>

## 5. Edge cases & failure modes

<Boundary and failure scenarios whose expected behavior is unspecified. Deliberately thorough.>

## 6. Architectural considerations & impact

<Systems-level view: affected components, boundaries, contracts, data flows, ripple effects. No implementation detail.>

## 7. External / ecosystem dependencies

<Other systems, teams, and processes across the company; external services; sequencing/blocking dependencies. List explicit unknowns as questions.>

## 8. Risks & assumptions

<Risks that could derail the story, and assumptions being made that must be validated in the meeting.>

## 9. Candidate solution directions (optional)

<1–2 possible approaches with trade-offs, to seed discussion. These are options, not decisions.>

## 10. Draft acceptance criteria (to react to)

<Testable draft ACs as a starting point for the team to refine — not final.>
```

Omit sections that genuinely don't apply, but keep sections 1–3 always.

## Step 6 — Handoff

Present a **brief** chat summary (do not dump the whole document): 3–5 headline open questions and the top risk. Point to the file, and recommend:

- Refine the story with the team using `REFINEMENT.md` as the agenda; update the ticket afterward.
- Once the story is understood, optionally run `/t2p-EXPLORE <ticket-id>` for domain terminology, then `/t2p-PLAN <ticket-id>`.

## Step 7 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.
