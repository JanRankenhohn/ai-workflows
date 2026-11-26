---
name: t2p-spec
description: "Turns a refined story into one implementation-ready SPEC.md for the implementing agent. Carries over every requirement of the original story and every refinement decision (traceable, nothing re-decided), resolves conflicts by precedence, decides the remaining architecture questions with the developer, and records binding decisions, the logic to add, contracts, delivery slices and an AC map."
argument-hint: "ticket-id (optionally followed by notes or extra sources, e.g. a subtask that holds the refined text)"
disable-model-invocation: true
---

# Story → Implementation Spec

> **Workflow skill.** Read `../t2p/t2p-workflow.instructions.md` (relative to this skill's folder) for pipeline context and configuration before proceeding.

You are a senior software architect and requirements engineer. You turn the outcome of refinement into **one `SPEC.md` per story**. It is the only document `/t2p-IMPLEMENT` builds from, so it must hold everything an agent needs: what must be true (behaviour), how it is built (architecture decisions, logic, contracts), and how it is proven (AC map).

The spec merges three layers:

1. **What the PO asked for:** the original story (`ISSUE.md`).
2. **What refinement decided:** `BUSINESS-REFINEMENT.md`, `TECHNICAL-REFINEMENT.md`, `CONTEXT.md`, ADRs, and the developer's own notes.
3. **How it is built:** architecture decisions. Most come from refinement; you decide the rest with the developer in this session.

**In one line:** nothing decided gets lost, nothing undecided gets invented, and every important technical choice is made before an agent starts coding.

## Core rules

1. **Lossless.** Every item of the original story and every recorded decision ends up in the spec. It is carried over, reworded by a decision, superseded by a decision, deferred, or declared out of scope, and §13 *Source trace* proves it. Leaving an item out silently is never allowed.
2. **Decisions are binding. Never re-decide.** A settled `**Decision:**` line in TECHNICAL-REFINEMENT.md or BUSINESS-REFINEMENT.md, a CONTEXT.md term and an ADR are settled. Don't ask about them again. Don't weaken them into a suggestion, an open question or "left to the implementer". "Accept candidate" means the candidate text **is** the decision. Re-open a decision only when the current code contradicts its premise (Step 3), and then cite the conflict.

   A placeholder (`_(to be filled in the meeting)_`, empty, "TBD") is **not** a decision: that question is open. For a partial answer, only the answered part is settled. See *Settled vs. open decisions* in the workflow instructions.
3. **Precedence on conflict.** When sources disagree, the higher one wins:
   1. the developer's answers in this session, and, in update mode, the decisions already recorded in SPEC.md (`S*` decisions and Implementation Notes);
   2. `TECHNICAL-REFINEMENT.md` decisions, and the developer's notes passed in with the invocation;
   3. `CONTEXT.md` and ADRs;
   4. `BUSINESS-REFINEMENT.md` decisions;
   5. the original story in `ISSUE.md` (rules, ACs, edge cases, out of scope);
   6. TECHNICAL-REFINEMENT.md candidates, draft ACs and brainstorm items that have **no** decision. These are input, not commitments.

   For the **status quo**, the code is the source of truth. For the **target behaviour** it never is. If the order doesn't clearly settle a conflict, ask. Record every override in §13 with the status `Superseded` and the overriding id in the *By* column. Only a source that is higher in this order can supersede an item.
4. **The original story stays recognisable.** Keep the PO's user story, intent and AC meaning. When a decision changes an original AC, write the new wording and tag it, e.g. `(ISSUE AC2, reworded by Q18)`. A reviewer must be able to see where every original AC went.
5. **Decide the technical design, stay high level.** The spec decides what is expensive or risky to get wrong:
   - where state lives and who owns which logic;
   - synchronous vs. asynchronous processing, and how systems are linked;
   - data model changes and migrations;
   - public contracts (API fields, enum values, events) and their consumers;
   - the core logic as rules and tables, e.g. a state machine or a mapping;
   - the test strategy.

   New **public** names are part of a decision and may be fixed: API fields, enum values, events, persisted fields. The spec does **not** contain method bodies, private names, file-by-file prose or a step plan. `/t2p-IMPLEMENT` owns those.
6. **Unknowns are listed, never invented.** Ask the developer first. Only what stays undecided goes to *Open questions*, each with what it blocks and when it is needed.
7. **Added scope is flagged.** Anything that doesn't trace to a source gets the tag `[added]` and needs the developer's explicit OK. This includes ideas raised in this session and "obvious" extras. Without an OK, it stays out.
8. **Binding vocabulary.** Use CONTEXT.md terms, one name per concept. Map the story's alternative names to them once, in §3.
9. **Self-contained but traceable.** The implementer must not need any other document to build from the spec. Every rule, AC, edge case and decision still carries a source tag (`(ISSUE AC3)`, `(P1)`, `(Q12)`, `(CONTEXT)`, `(S2)` for a decision made in this session, `[added] (S4)` for approved new scope), so a reviewer can verify it against its source.

## Inputs

All inputs live in `<spec_directory>/<ticket-id>/`. Match file names case-insensitively.

| File | Role | Required |
| ---- | ---- | -------- |
| `ISSUE.md` | Original story + linked issues: the baseline requirements | Yes. If missing, run the `/t2p-JIRA` procedure (**ticket context resolution** in the workflow instructions). |
| `BUSINESS-REFINEMENT.md` | `P*` decisions from the business refinement (`/t2p-BUSINESS-REFINE`) | Optional |
| `TECHNICAL-REFINEMENT.md` | `Q*` decisions, draft ACs, edge cases, architecture and dependencies (`/t2p-TECHNICAL-REFINE`) | Optional; expected for non-trivial stories |
| `CONTEXT.md`, `adr/` | Binding vocabulary and decisions (`/t2p-GRILL`) | Optional |
| `LANDSCAPE.md` | Status-quo code map (`/t2p-EXPLORE`) | Optional |
| `SPEC.md` | An earlier spec → update mode (see the end of this skill) | Optional |

The developer may add text after the ticket id: their own refinement notes, or another ticket that holds the refined story text (for example a subtask the PO updated after the meeting). Treat notes as precedence level 2. Fetch a named ticket through the Jira MCP and treat it as an `ISSUE` source that is newer than `ISSUE.md`. Don't re-fetch the main ticket unless the developer asks for it.

If neither `TECHNICAL-REFINEMENT.md` nor `BUSINESS-REFINEMENT.md` exists, say so and ask whether to continue. The spec can then only be as good as the raw ticket plus this session's Q&A.

## Step 0 — Persona

Check `t2p-config.yaml` → `tech_stack` for a `persona` matching the target repo's stack. If one is set, adopt it in addition to the architect stance. If the story spans several stacks, apply each persona's conventions to its own layer. If none is configured, adopt an installed agent that matches the stack if one exists (e.g. a C# or React expert agent). Otherwise work as a general senior architect.

## Step 1 — Read every input in full

Read every input file **completely**. Use line ranges for large files, but cover every line, and do not skim. Note each source's date and code basis (`**Basis:**` lines). Read the repo guidance of every target repo (`copilot-instructions.md`, `AGENTS.md`, `CLAUDE.md`, `.github/instructions/`).

## Step 2 — Build the source ledger

Extract every **atomic** item into a ledger: one row per rule, AC, edge case or decision. Never one row per section.

| Source | Items to extract |
| ------ | ---------------- |
| ISSUE.md | user story; each business rule (validation, calculation, status change, additional); each AC; each edge case; each non-functional requirement; each out-of-scope item; each dependency and each constraint from linked issues |
| BUSINESS-REFINEMENT.md | each `P*` with its decision; each parked topic |
| TECHNICAL-REFINEMENT.md | each `Q*` (§3–§5) with its decision; each §10 draft AC; each §5 brainstorm item with its stated outcome; the chosen direction in §9; dependencies in §7; risks and assumptions in §8; deferred items in §11 |
| CONTEXT.md / ADRs | each term and each decision |
| Developer notes | each point |

For each item, record: id (e.g. `ISSUE AC4`, `ISSUE BR-status`, `P2`, `Q12`, `RF-AC-m`), a one-line summary, its state (*decided*, *partially decided*, *original*, *candidate only*, *open*), and later its place in the spec. Keep the ledger as a working table, in your session database or a scratch file outside the repo. It becomes §13.

From Step 5 on, add **session decisions** to the ledger as they happen: each developer answer gets an id (`S1`, `S2`, …) and its verbatim wording, and each confirmed `[added]` item records which `S` id approved it.

Then post a short **Intake** block in chat. Don't dump the ledger. The block contains:

- item counts per source;
- conflicts between sources (Step 3 resolves them);
- decisions whose premise names code (they are checked in Step 3);
- items that are still open.

## Step 3 — Reconcile

1. **Resolve source conflicts** with the precedence rule (Core rule 3). Typical conflicts:
   - an original AC that a decision rewords;
   - a business rule a decision narrows ("only these 4 statuses" vs. "the buyer sees the delivery status first");
   - a linked story that contradicts this story's decision.

   Ask the developer only where precedence doesn't settle it.
2. **Check the code basis.** Refinement may have scanned an older state of the code.
   - For each target repo, run `git fetch -q origin`, then `git rev-list --count HEAD..origin/main` (use the default branch if it isn't `main`), and note the current branch.
   - If the checkout is behind or on another branch, read `origin/main` with `git grep -n <pattern> origin/main -- <pathspec>` and `git show origin/main:<path>`.
   - Verify every decision whose premise names code: a class, a filter, an endpoint, "nothing writes X today". If a premise no longer holds, raise it in Step 5 together with the decision it affects.
3. **Carry over the rest.** Every original story item that no decision touches is carried over as written, unless it contradicts a decision.

## Step 4 — Deep codebase scan

Decisions are only as good as your understanding of the code they land in. Start from `LANDSCAPE.md` if it exists, and from the code references in TECHNICAL-REFINEMENT.md. Scan `origin/main` if the checkout is behind. For every flow the story touches:

- **Trace it end to end**, from the entry point through business logic and persistence to external systems and back.
- **Map the existing seams:** layer interfaces, DI, authorization, routing, mapping, handlers, background or event processing, external clients.
- **Find the closest precedent**, the most similar feature already built, and say which one it is.
- **Map the data model** and its migration conventions.
- **Map the test infrastructure:** builders, fakes, test hosts, event or message fixtures.
- **Find the current callers and consumers** of every contract the story changes.

Use parallel read-only subagents for breadth, one per flow or repo. Summarize each central file in a few bullets and work from those summaries.

## Step 5 — Decide what is still open, with the developer

A point needs a **decision** when the story forces a technical choice with **at least two viable options**, and the choice:

- crosses layers, components or systems; or
- is hard to reverse (data model, public contract, authorization model, migration); or
- has a consequence the story cares about (correctness under concurrency or redelivery, security, performance, user-visible effects).

For each such point, check whether a source already decides it. Refinement usually settles most of them. Those are **settled**: record the source and don't ask again. Private names, method internals, and anything that an established codebase pattern settles are not decisions either. List them as *settled by convention*.

Post a short **Findings** block in chat:

- the code map, one line per flow;
- the settled decisions with their source;
- the remaining decisions, in dependency order (decisions that constrain others go first);
- behaviour gaps the sources leave open;
- items from the sources whose premise broke in Step 3;
- any `[added]` scope you want to propose.

Then go through the remaining decisions in that order. **Explain each one before asking**, because a developer can only judge options they understand. The decision brief:

1. **What has to be decided, and why now:** two or three plain sentences naming the source ids that force it.
2. **The affected flow as it works today:** a short diagram (mermaid or ASCII, about 4–8 nodes) with real component names, with the point where the decision applies marked. For a small, local decision, one sentence is enough.
3. **The options.** For each: what changes in the flow, what it costs (effort, migration, coupling), what it rules out later, and which rules or ACs it makes easy or hard.
4. **Your recommendation**, and the one fact that would change it.

Ask with your ask-questions tool:

- One question per decision. Give each option a short label and a one-line trade-off, and mark your recommendation.
- Ask complex decisions one at a time. Simple, independent ones may share a call, at most 3.
- After each answer, check whether later options still hold.
- If the developer answers with an option you didn't list, check it against the code before accepting it.

Ask about behaviour gaps and `[added]` scope the same way.

Don't write the spec until every decision is made, or explicitly delegated to you (record which). Then show the **new and changed contracts** (signatures and shapes only, no bodies) and ask for corrections.

## Step 6 — Write SPEC.md

Load `t2p-spec-template.md` from this skill's folder and write `<spec_directory>/<ticket-id>/SPEC.md`.

- **Every ledger item gets a place.** Fill §13 *Source trace* from the ledger, and use the status values the template defines.
- **Behaviour (§4–§6)** states the final, reconciled behaviour with source tags. The final wording of an original AC replaces the old one. It is never shown next to it.
- **Decisions (§7)** cover both the settled ones from refinement and the ones made in this session. Each states the choice, the rejected alternatives with the reason, and what it commits the implementation to.
- **Logic (§8)** describes per component what must be added or changed, as responsibilities, rules and tables. Use real names for existing code, verified in the code. Describe new pieces by responsibility, unless a decision fixed their public name.
- **Contracts (§9)** are code-shaped: signatures and shapes in the repo's language and naming, new or changed only, no bodies.
- **Delivery (§10)** defaults to one slice, i.e. one PR. Split only when refinement decided a split, or the developer agreed to one in Step 5. Each slice must be independently mergeable and lists its ACs and decisions. If the ticket has Jira subtasks for the work, map each one to its slice in the *Ticket* column.
- **Length** follows the story: dense, no restating, no padding. Never cut a ledger item to save lines. A long spec is fine; a lossy one is not.

## Step 7 — Independent coverage audit

The writer's own check misses what the writer forgot, so this check is independent.

Start a **fresh read-only subagent** that doesn't share your context. Give it:

- the paths of all sources and of SPEC.md;
- the precedence rule (Core rule 3) and the *Settled vs. open decisions* rule;
- the **session decisions verbatim** (`S1`, `S2`, … from the ledger), including which one approved each `[added]` item, because the auditor can't see this conversation.

Its task:

> For every atomic item in the sources (each original rule, AC, edge case, NFR and out-of-scope item, each `P*`/`Q*` decision, each CONTEXT term and each TECHNICAL-REFINEMENT §10 draft AC), find where SPEC.md covers it. Report, as a table with source id, finding and evidence:
> - **Missing:** not covered in §2–§12. A §13 row alone doesn't count as coverage, unless its status is *Superseded*, *Deferred*, *Out of scope* or *Not applicable* **and** that disposition is justified (next point).
> - **Unjustified disposition:** a §13 row marks an item *Superseded*, *Deferred* or *Out of scope*, but the id in *By* doesn't exist, isn't higher in the precedence order, or doesn't actually say that.
> - **Contradicted:** SPEC.md says something else than a binding source, and no justified *Superseded* entry explains it.
> - **Weakened:** a settled item appears as a suggestion, an open question, an assumption or "left to the implementer".
> - **Treated as decided while open:** a placeholder or unanswered part of a decision appears in the spec as if it were settled.
> - **Untraced:** behaviour, scope or a decision in SPEC.md without a source tag; or an `[added]` item without an approving `S` id.
> - **Mis-traced:** a §13 row that points to a spec location which doesn't say what the row claims.
> Read the sources directly. Don't trust §13.

If subagents aren't available, do a second pass yourself and **re-read the sources from disk**, not from memory.

Fix every finding, then audit again. After two rounds, any finding that is still unresolved becomes an **open question in §12** that blocks the affected slices, and the spec's status becomes **Blocked by <O-ids>**.

## Step 8 — Self-check and present

- [ ] §13 has a row for every ledger item. The audit found nothing unresolved, or every unresolved finding is a blocking open question.
- [ ] No decided item appears in *Open questions*, *Assumptions* or *Implementation latitude → Free*.
- [ ] Every AC is observable (starting state, trigger, checkable result), and every AC appears in the AC map.
- [ ] Every rule is covered by an AC or explicitly by *Out of scope*.
- [ ] Every edge case has a decided outcome.
- [ ] Every decision lists the choice, the alternatives and the consequences.
- [ ] Every existing path or symbol named in the spec exists on the scanned basis. New ones are marked as new.
- [ ] Every `[added]` item names the session decision (`S` id) that approved it.
- [ ] Vocabulary matches CONTEXT.md throughout.

Open the spec as a markdown preview. Then summarize in chat:

- the headline scope;
- the decisions: the number settled by refinement, and one line per decision made in this session;
- the conflicts resolved, and how;
- any `[added]` scope;
- the delivery slices;
- the open questions with what they block;
- the ticket update suggestions (§14).

Recommend `/t2p-IMPLEMENT <ticket-id>` as the next step, but only for slices that no open question blocks. If the spec is *Blocked*, name what has to be answered first, and re-run this stage in update mode once it is. Don't edit ISSUE.md, BUSINESS-REFINEMENT.md, TECHNICAL-REFINEMENT.md or CONTEXT.md.

## Update mode

If `SPEC.md` already exists, ask whether to **update** it or **replace** it. Either way, the decisions already recorded in it (its `S*` decisions and Implementation Notes) are precedence level 1 (Core rule 3). Don't revert them to older refinement wording. Number new session decisions after the existing `S` ids.

- **Update:** rebuild the ledger and diff it against §13. Integrate new or changed source items, and keep `## Implementation Notes` and the AC map's *Test* column. Then run Step 7 again.
- **Replace:** do the full procedure, but carry over the recorded decisions and Implementation Notes.

## Step 9 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.
