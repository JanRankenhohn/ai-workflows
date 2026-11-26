---
name: t2p-grill
description: "Optional domain grilling session. An interactive grilling session that pressure-tests your understanding of the domain and pins down the vocabulary — including the new concepts being introduced — before planning. Produces CONTEXT.md glossary and optional ADRs."
argument-hint: "ticket-id (or paste ticket details)"
disable-model-invocation: true
---

# Domain Grilling

> **Workflow skill.** Read `../t2p/t2p-workflow.instructions.md` (relative to this skill's folder) for pipeline context and configuration before proceeding.

Interactive grilling session to resolve ambiguity, sharpen terminology, and surface hidden complexity. Within the pipeline it runs **after `/t2p-EXPLORE`** (so the grilling is grounded in the code you just walked) and **before `/t2p-SPEC`**. Where EXPLORE *teaches* you the code, GRILL *grills* you — pressure-testing your mental model of the domain and pinning down the vocabulary, including the **new concepts** you're about to introduce.

**In one line:** for a story you understand but whose vocabulary is slippery — resolve terms into a binding glossary. TECHNICAL-REFINE interrogates the story; EXPLORE teaches you the code; GRILL grills you on the domain and the new-implementation vocabulary; SPEC turns it all into the implementation spec.

## Step 1 — Gather ticket context

Resolve the ticket through the local snapshot, following the **ticket context resolution** procedure in `t2p-workflow.instructions.md`: read `<spec_directory>/<ticket-id>/ISSUE.md` if it exists; otherwise run the `/t2p-JIRA` fetch-and-persist procedure automatically to create it (or ask the user to paste details when Jira is unavailable), then continue. Use `ISSUE.md` as the ticket source — it already consolidates the main ticket, parent/epic, subtasks, and linked issues. Extract key domain terms, entity names, and relationships as starting points.

**TECHNICAL-REFINEMENT.md (if present):** If `<spec_directory>/<ticket-id>/TECHNICAL-REFINEMENT.md` exists (from `/t2p-TECHNICAL-REFINE`), read the whole file and mine it for grilling seeds — pull its **ambiguities & contradictions** and vocabulary-related **open questions** into this session, and **respect its inline `**Decision:**` answers** (don't re-grill a term that's already been decided). Resolve the terminology ones into CONTEXT.md; leave non-vocabulary questions (architecture, sequencing, ecosystem) for `/t2p-SPEC`. This is a read-if-present enhancement — TECHNICAL-REFINE is optional and TECHNICAL-REFINEMENT.md usually won't exist.

**LANDSCAPE.md (if present):** If `<spec_directory>/<ticket-id>/LANDSCAPE.md` exists (from `/t2p-EXPLORE`), read it and use its flow map, key hops, and gotchas as grounding for the grilling — you already know how the code behaves, so challenge the domain terms against that reality and reuse its file+line references instead of re-discovering the code.

**JQL quoting:** Always quote issue key values in JQL queries (e.g., `parent = "PROJ-123"`, not `parent = PROJ-123`). Project keys containing underscores or other special characters break unquoted JQL parsing.

## Step 2 — Proactive codebase exploration

Before asking the user anything, search the codebase for domain terms from the ticket — entity names, service names, model names, type definitions. Identify naming conventions and spot contradictions between ticket language and code. Also check for existing `CONTEXT.md` or `docs/adr/` files.

Scan discipline: search/grep freely, read only relevant sections via line ranges, max 5 full file reads. This scan is for **terminology and naming alignment** — not architectural fit (that's `/t2p-TECHNICAL-REFINE`) or the target design (that's `/t2p-SPEC`).

## Step 3 — Present findings and start grilling

Present a compact summary: domain terms found, how they map to code, and conflicts/gaps. Then begin the interactive grilling session — **one question at a time**, waiting for each answer.

### Grilling behaviors

- **Seed from TECHNICAL-REFINEMENT.md.** If a `TECHNICAL-REFINEMENT.md` exists, start from its flagged ambiguities and open questions — turn each vocabulary-related one into a grilling question rather than re-deriving them from scratch.
- **Challenge terminology.** When the user uses a term that conflicts with the existing language in CONTEXT.md, call it out immediately. _"Your glossary defines 'cancellation' as X, but you seem to mean Y — which is it?"_
- **Sharpen fuzzy language.** When the user uses vague or overloaded terms, propose a precise canonical term. _"You're saying 'account' — do you mean the Customer or the User? Those are different things."_
- **Discuss concrete scenarios.** When domain relationships are being discussed, stress-test them with specific scenarios. Invent scenarios that probe edge cases and force the user to be precise about the boundaries between concepts.
- **Cross-reference with code.** When the user states how something works, check whether the code agrees. If you find a contradiction, surface it: _"Your code cancels entire Orders, but you just said partial cancellation is possible — which is right?"_
- **Explore instead of asking.** If a question can be answered by reading the code, read the code.
- **Delivery.** Use your ask-questions tool for all grilling questions. Provide selectable options when the answer space is bounded (e.g., enum values, yes/no, pick-from-list). Use freeform when the answer requires explanation.

## Step 4 — Capture artifacts inline

### CONTEXT.md

Update `<spec_directory>/<ticket-id>/CONTEXT.md` as terms are resolved — don't batch. Create the file lazily on first term.

```markdown
# <Context Name>

<One sentence: what this context covers.>

## Language

**<Term>**: <One or two sentence definition.>
_Avoid_: <synonym1>, <synonym2>
```

Rules: be opinionated (pick one term, list others as _Avoid_), keep definitions tight, only domain-specific terms, show relationships, no implementation details. Include both **existing** domain terms and the **new concepts** this story introduces — the glossary is what keeps SPEC and IMPLEMENT naming things consistently. CONTEXT.md is a glossary — not a spec.

### ADRs (sparingly)

Only create an ADR when **all three** hold: (1) hard to reverse, (2) surprising without context, (3) result of a real trade-off. Format: title + 1-3 sentence summary. Save to `<spec_directory>/<ticket-id>/adr/NNNN-<slug>.md`.

## Step 5 — Handoff

Summarize: terms defined, ADRs created, key insights (2-3 bullets), and recommend _"Run `/t2p-SPEC <ticket-id>`"_.

## Step 6 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.
