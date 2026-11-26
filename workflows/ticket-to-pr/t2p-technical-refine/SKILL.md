---
name: t2p-technical-refine
description: "Technical pre-refinement of a story that is not yet ready for development. Interrogates it above the code level (quality, ambiguity, edge cases, architecture, ecosystem), checks the code with deep-dive subagents, and writes a meeting-ready TECHNICAL-REFINEMENT.md of open questions with candidate answers. Afterwards stays available as a critical sparring partner and edits the document only with approval. Use before the dev refinement meeting. Not for the PO's business questions (use /t2p-BUSINESS-REFINE) or the implementation spec (use /t2p-SPEC)."
argument-hint: "ticket-id [your refinement notes]"
disable-model-invocation: true
---

# Technical Refinement

> **Workflow skill.** Read `../t2p/t2p-workflow.instructions.md` (relative to this skill's folder) for pipeline context and configuration before proceeding. *Italic* names below refer to its sections and conventions.

Prepare a story that is **not yet ready for development** for the dev refinement meeting by capturing every open question **in TECHNICAL-REFINEMENT.md** as the meeting agenda.

TECHNICAL-REFINE stands on its own. It can be the first stage run on a story or follow any other; artifacts from other stages sharpen it when they exist but are never required.

Copy this checklist and track your progress:

```
TECHNICAL-REFINE progress:
- [ ] Step 1: Context gathered
- [ ] Step 2: Steering questions asked (or skipped)
- [ ] Step 3: Codebase oriented, deep dives done
- [ ] Step 4: Analysis done
- [ ] Step 5: TECHNICAL-REFINEMENT.md written
- [ ] Step 6: Document check passed
- [ ] Step 7: Handoff given
```

## Step 0 — Adopt the persona

Read [technical-refinement-persona.md](technical-refinement-persona.md) and adopt it for the whole session. Its mindset, analysis lenses, and boundaries apply to every step below.

## Step 1 — Gather context

- **Ticket:** resolve `ISSUE.md` via *Ticket context resolution*. CONTEXT.md, ADRs, and LANDSCAPE.md are read per the workflow conventions when they exist; start Step 3 from LANDSCAPE.md.
- **Developer notes:** text after the ticket ID, or attached notes, weigh as much as the ticket. Turn each point into a question or a finding.
- **BUSINESS-REFINEMENT.md** (if it exists): seed the analysis from its *Parked for dev refinement* topics, *Today in the system* facts, and *Dependencies*. Its settled `P*` decisions are binding (*Decisions flow forward*).
- **TECHNICAL-REFINEMENT.md** (if it exists): a previous run; update it in place (Step 5).
- **Docs:** consult linked Confluence or architecture pages when relevant and available.

## Step 2 — Quick steering questions (optional)

Ask **one** batch of at most 3–4 broad, skippable questions with the ask-questions tool, and only about what Step 1 didn't answer: what the meeting must decide or unblock, which systems or teams the story touches, and known constraints (deadlines, decisions made elsewhere). A skipped question never blocks; it becomes an open question in the document.

## Step 3 — Orient in the codebase

1. **Freshness.** Follow *Code freshness*; the basis goes into the header.
2. **System-level scan.** Search the story's domain terms (entities, services, endpoints, config keys) to see which components, boundaries, and contracts are in play and how the change ripples through them. The aim is architectural fit and blast radius, not terminology (`/t2p-GRILL`) or the detailed design (`/t2p-SPEC`).
3. **Deep dives.** When a question, assumption, or risk hinges on how the code actually behaves, send a read-only subagent to investigate it, in parallel where independent. Let it go as deep as it needs to understand the issue. Brief it with the question, the repo and ref, and your starting points; ask for a verdict with evidence (file paths).

## Step 4 — Analyze

Apply the persona's lenses to the story and to what Step 3 found. Every unknown you can't settle from the ticket, code, or docs becomes an open question.

## Step 5 — Write TECHNICAL-REFINEMENT.md

Read [technical-refinement-template.md](technical-refinement-template.md) and write `<spec_directory>/<ticket-id>/TECHNICAL-REFINEMENT.md` in its structure, following its section rules.

**Re-run on an existing TECHNICAL-REFINEMENT.md:** update it in place, keeping IDs and decisions stable (rule 4 of *Editing a document after handoff*).

## Step 6 — Check the document

Re-read TECHNICAL-REFINEMENT.md against every section rule in the template and the persona's boundaries, and confirm that each developer note became a question or a finding and the **Basis** line is filled. Fix every failure, then check again. Hand off only when everything passes.

## Step 7 — Handoff

In chat, give a **brief** summary only: 3–5 headline open questions, the top risk, and a link to the file. Offer to work through the open questions together now (see *Discussion mode*). Recommend:

- Use TECHNICAL-REFINEMENT.md as the meeting agenda. Afterwards, fill each `**Decision:**` line precisely enough to build from (if you write "accept candidate", adjust the candidate first when the team agreed on something slightly different), list what's still open in §11, and update the ticket.
- Continue with whichever stage helps next: `/t2p-EXPLORE` (unfamiliar code), `/t2p-GRILL` (slippery vocabulary), or `/t2p-SPEC <ticket-id>` once the story is understood.

## Step 8 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.

## Discussion mode (rest of the session)

After the handoff the developer often stays in this chat to discuss the open questions and look for solutions. For the rest of the session:

- **Stay critical.** Keep the persona: challenge proposals including the developer's, name trade-offs, consequences and new edge cases, and check claims against the code (Step 3 deep dives again where useful). Don't just agree.
- **TECHNICAL-REFINEMENT.md is read-only by default.** Change it only through *Editing a document after handoff*.
- **The meeting decides.** Discussion results usually sharpen a question's context, options or candidate. Fill a `**Decision:**` line only when the developer explicitly says the point is decided.