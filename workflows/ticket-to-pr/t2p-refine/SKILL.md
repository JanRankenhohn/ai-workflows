---
name: t2p-refine
description: "Optional pre-refinement analysis. Interrogates a draft story for quality above the code level and produces a meeting-ready REFINEMENT.md of open questions, edge cases, architectural impact, and candidate directions. No live Q&A quiz — the document is the deliverable."
argument-hint: "ticket-id (or paste ticket details)"
disable-model-invocation: true
---

# Story Refinement

> **Workflow skill.** Read `../t2p/t2p-workflow.instructions.md` (relative to this skill's folder) for pipeline context and configuration before proceeding.

Pre-refinement analysis for a story that is **not yet ready for development**. This stage runs **before `/t2p-EXPLORE`** — while the story is still fuzzy — to prepare a document that a team can work through in a refinement meeting. It reasons **above the code**: consistency, completeness, ambiguity, edge cases, architecture, and ecosystem dependencies.

**It does not run a live Q&A quiz.** You often cannot answer every point on the spot — that's the point. Open questions are captured **in the document** as a meeting agenda, not fired at you in chat.

**In one line:** for a story too fuzzy to build — surface what's unclear as a meeting agenda. GRILL later sharpens vocabulary; PLAN slices the work into PRs.

## Step 0 — Adopt the refinement persona (from config)

Read `refinement.persona_agent` from `t2p-config.yaml`:

- **If it names an agent** (e.g. `refinement-analyst`), load that agent's `.agent.md` — it is installed separately at user level, not next to these skills (search for `<persona_agent>.agent.md`) — and adopt its persona and mindset for the whole session. The persona is **not** shipped with the workflow; it is referenced by name so you can swap it for your own.
- **If it is `false` or unset**, proceed with the built-in analyst stance: a Business Analyst + Software Architect + critical-thinking sparring partner who reasons above the code, challenges assumptions, thinks in edge cases, and never writes code or mutates the ticket.

Either way, apply these **analysis lenses** throughout: consistency, validity, meaningfulness, completeness, unambiguity, edge cases & failure modes, architecture & impact, and ecosystem & dependencies.

## Step 1 — Gather ticket context

Resolve the ticket through the local snapshot, following the **ticket context resolution** procedure in `t2p-workflow.instructions.md`:

- Read `<spec_directory>/<ticket-id>/ISSUE.md` if it exists — it already consolidates the **main ticket**, **parent/epic goal**, **subtasks**, and **linked issues**. Treat it as the ticket source.
- If it does not exist, run the `/t2p-JIRA` fetch-and-persist procedure automatically to create it (fetching via Jira, or asking the user to paste details when Jira is disabled/unavailable), then continue.

**JQL quoting:** Always quote issue key values in JQL (e.g., `parent = "PROJ-123"`).

**CONTEXT.md:** REFINE normally runs before GRILL, so `<spec_directory>/<ticket-id>/CONTEXT.md` usually won't exist. If it does (a re-run, or GRILL ran first), read it and treat its terms as binding vocabulary.

**LANDSCAPE.md:** REFINE normally runs before EXPLORE, so `<spec_directory>/<ticket-id>/LANDSCAPE.md` usually won't exist. If it does (EXPLORE ran first, or an out-of-order run), read it as the **status-quo code map** and lean on its flow map, key hops, and gotchas instead of re-deriving the architecture scan in Step 3. It describes the **current** implementation, not the target design.

## Step 2 — Light context intake (brief, optional)

Before analysis, ask **one small batch** (max 3–4) of broad, high-level questions **using your ask-questions tool** to steer the analysis. Keep them answerable and skippable — this is not the refinement itself. Focus on things the developer plausibly knows:

- **Meeting goal / scope** — what does this refinement need to decide or unblock?
- **Ecosystem** — which external systems, teams, or processes does this story likely touch?
- **Known constraints** — deadlines, hard boundaries, decisions already made elsewhere.

If the user skips a question, do **not** block — record the gap as an open question in the document instead.

## Step 3 — High-level architecture & codebase orientation

Orient yourself at a **systems level**, not implementation level. Search the codebase for the story's key domain terms (entities, services, endpoints, config keys) to understand which components and boundaries are in play and how the story ripples through them.

Scan discipline: search/grep freely; read only what's needed to understand structure and boundaries. Prefer grep-first and read files in **line ranges** rather than whole. Budget **up to ~10 full file reads** — and when the story builds on a substantial existing implementation (e.g. a cloned/sibling ticket already shipped much of the code), read as many as you genuinely need to map the status quo, staying grep-first to keep it efficient. **If a `LANDSCAPE.md` already exists (see Step 1), start from it and only scan to fill gaps or verify — don't re-derive the whole map.** This scan is for **architectural fit and blast radius** — not terminology (that's `/t2p-GRILL`), not a file-level change list (that's `/t2p-PLAN`), and not implementation detail (that's `/t2p-SPEC`).

If Confluence/architecture docs are available and relevant, consult them for ecosystem context.

## Step 4 — Analyze across the lenses

Apply the analysis lenses (Step 0) to the story. Deliberately invent boundary and failure scenarios and ask how each should behave. Turn every unknown you can't resolve from the ticket, code, or docs into an explicit open question rather than guessing.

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

<The heart of the document. Group by theme. Give every question a **stable unique ID** `Q1`, `Q2`, … that does NOT restart per theme group — it must be unique across the whole document so decisions and cross-references stay unambiguous. For each question: what to decide, why it matters, and a candidate answer / options / hypothesis where possible. Mark who might answer if known. Add a `**Decision:** _(to be filled in the meeting)_` line under each — that inline line is where the answer is recorded and is the source of truth downstream stages read.>

## 4. Ambiguities & contradictions

<Specific terms or statements that are unclear, overloaded, or conflict — with a proposed precise meaning to confirm. Give each a unique ID continuing the same sequence as §3 (`Q7`, `Q8`, …) and add a `**Decision:** _(to be filled in the meeting)_` line so it can be resolved in place.>

## 5. Edge cases & failure modes

<Boundary and failure scenarios whose expected behavior is unspecified. Deliberately thorough. This is primarily a stress-test inventory that seeds the questions above — promote any case that genuinely needs a ruling into a §3 question. Where an edge case warrants its own decision without duplicating it into §3, you MAY give it a unique ID continuing the same sequence (`Q9`, `Q10`, …) and add an optional `**Decision:** _(to be filled in the meeting)_` line so it can be resolved in place. Cases left without an ID are brainstorm items, not commitments to decide.>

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

## 11. Open / deferred items (optional)

<Optional, human-facing convenience index. Answers are recorded **inline** under each question as `**Decision:**` lines (§3–§5) — those are the source of truth, and downstream stages (/t2p-GRILL, /t2p-PLAN) read the whole file and consume them directly. This table is only a quick roll-up of what is still open or deferred after the meeting; list unresolved Q-IDs here, or omit the section entirely when nothing is outstanding.>

| Q-ID | Still open / deferred — why |
| ---- | -------------------------- |
|      |                            |
```

Omit sections that genuinely don't apply, but keep sections 1–3 always. Record every answer inline in its question's `**Decision:**` line (the source of truth); §11 is an optional roll-up of still-open items — leave it empty or omit it when nothing is outstanding.

## Step 6 — Handoff

Present a **brief** chat summary (do not dump the whole document): 3–5 headline open questions and the top risk. Point to the file, and recommend:

- Refine the story with the team using `REFINEMENT.md` as the agenda; after the meeting, record each answer inline in its question's `**Decision:**` line (the source of truth downstream stages read), note any still-open items in §11, and update the ticket.
- Once the story is understood, optionally run `/t2p-EXPLORE <ticket-id>` to walk the current implementation and `/t2p-GRILL <ticket-id>` to grill the domain, then `/t2p-PLAN <ticket-id>`.

## Step 7 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.
