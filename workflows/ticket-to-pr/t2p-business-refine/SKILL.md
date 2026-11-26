---
name: t2p-business-refine
description: "Business-level refinement of a story. Checks the story, and optionally the developer's first thoughts, against how the system works today and writes BUSINESS-REFINEMENT.md: a readiness verdict, at most 15 plain-language questions for the PO with the referenced ACs quoted verbatim, facts about today's system, dependencies on other tickets, hygiene fixes, a split suggestion, and technical topics parked for /t2p-TECHNICAL-REFINE. Use before a story is discussed with the PO or business stakeholders. Not for the deep technical refinement (use /t2p-TECHNICAL-REFINE) or for writing the spec (use /t2p-SPEC)."
argument-hint: "ticket-id [your first thoughts on the story]"
disable-model-invocation: true
---

# Business Refinement

> **Workflow skill.** Read `../t2p/t2p-workflow.instructions.md` (relative to this skill's folder) for pipeline context and configuration before proceeding.

Refine a story at the **business level** before it is discussed with the PO or business
stakeholders. The goal is a **focused agenda**: the business questions that actually change what
gets built, each explained so clearly that a reader understands it without opening the story; the
facts about today's system the PO may not know; how the story depends on other tickets; and a list
of trivial fixes that should not use up meeting time.

This is the **business-level pass**. The deep technical pass (architecture, failure modes,
concurrency, contracts) comes later in `/t2p-TECHNICAL-REFINE`. Do not do its job here. Park technical
topics instead (see Step 8).

**In one line:** look deep enough into today's system to ask the right questions, and ask them in
the PO's language. Ask sharp questions, ranked by impact, and explain each one so it can't be
misread.

Copy this checklist and track your progress:

```
BUSINESS-REFINE progress:
- [ ] Step 1: Story, neighbours, and developer's input gathered
- [ ] Step 2: Status quo checked (or "greenfield" noted)
- [ ] Step 3: Candidate questions found
- [ ] Step 4: Deep-dive subagents run where needed
- [ ] Step 5: Questions filtered and ranked, verdict set
- [ ] Step 6: Dependencies mapped
- [ ] Step 7: Hygiene fixes collected
- [ ] Step 8: Parked topics collected
- [ ] Step 9: BUSINESS-REFINEMENT.md written from the template
- [ ] Step 10: Document check passed
- [ ] Step 11: Handoff given
```

## Core rules

1. **Hard budget: max 15 discussion questions.** Never pad to reach the cap. If you find more,
   keep the highest-impact ones and drop or park the rest.
2. **The PO test.** Every question must be answerable by a PO or business stakeholder without
   asking a developer. If answering it needs knowledge of the code, data model, infrastructure, or
   failure handling, it is **parked**, not asked.
3. **Business language only.** No class names, tables, endpoints, HTTP codes, transactions, or
   frameworks in questions, in "Today in the system", or in "Dependencies". Describe what a user
   would see or what the business would notice.
4. **Look deep, speak shallow.** The code check (Steps 2 and 4) may go as deep as needed to
   understand what users see today. Only its **consequences** reach the document, phrased as
   observable facts: "Today nothing ever marks a request as completed, so buyers never see a
   completed request."
5. **Explain, don't hint.** Each question stands on its own, with every referenced AC quoted
   verbatim (see *Writing a question* in [business-refinement-template.md](business-refinement-template.md)).
6. **Hygiene is not discussion.** Fixes that need no discussion go in the hygiene list (Step 7).
7. **Every question earns its place.** Each must state *why it matters* (what changes in scope,
   behaviour, or effort depending on the answer) and offer a candidate answer or options to react to.
8. **Don't invent requirements.** Point out gaps and propose options. Never decide on the PO's
   behalf.
9. **The developer's input is a lead, not a fact.** Check it before you build on it (Step 1,
   item 5).

## Step 1 — Gather the story, its neighbours, and the developer's input

1. **Ticket.** Resolve `ISSUE.md` via *Ticket context resolution* in the workflow instructions.
2. **Neighbours (important for consistency and for the Dependencies section).** Check the parent
   epic and its **sibling stories**. ISSUE.md lists the linked issues. Fetch the siblings via JQL if
   needed, e.g. `parent = "<EPIC-KEY>"` or `"Epic Link" = "<EPIC-KEY>"`. If the
   story has no epic or few links, also run a short text search for stories on the same topic
   (e.g. `project = "<KEY>" AND text ~ "<topic>" ORDER BY updated DESC`). Read only the summaries,
   statuses, and the relevant parts of the descriptions. You are looking for:
   - shared behaviour defined differently (error texts, dialogs, validation, stepper/status rules)
   - overlapping or duplicated scope
   - ordering dependencies ("this needs X from story #1", "story #4 builds on this one")
   - statements that contradict this story
   - sibling work that is already built or merged and changes what this story starts from
3. **Linked designs and specifications.** If the story links a design or specification page (e.g. on
   Confluence) and the matching MCP is available, read the parts relevant to the story. Note
   where the story deviates from it.
4. **Earlier results.** If `TECHNICAL-REFINEMENT.md` or a previous `BUSINESS-REFINEMENT.md` already exists in
   `<spec_directory>/<ticket-id>/`, read it and do not re-ask questions that already have a
   settled decision (see *Settled vs. open decisions*). If `LANDSCAPE.md` exists, start Step 2
   from it.
5. **Developer's input (optional).** The developer often starts this skill with their own first thoughts
   about the story: everything after the ticket ID, or text or files they attached. If there is
   none, skip this item. Otherwise split the input into separate **thoughts** (one concern,
   suspicion, idea, or question each) and keep each as a lead to check:
   - Use it as a **seed** for Steps 2–4: it often points to the flow to trace or the conflict to
     look for.
   - **Check it.** Confirm or refute it against the story and today's system. Never copy it into
     the document unchecked.
   - **Route it.** Each thought ends up in exactly one place: it becomes or sharpens a question,
     becomes a fact, a dependency, or a hygiene item, is parked (a technical thought), or is
     dropped with a short reason (already answered by the story, refuted by the code, or out of
     scope).
   - Record where each thought ended up. The document lists this in its "Your input" section.

Do **not** run a Q&A with the user before the analysis. Proceed directly.

## Step 2 — Status-quo check against the system

A PO story describes a change. Many of the most important PO questions only become visible when you
know what the system does **today**: data that already exists, behaviour users already rely on,
statuses that are never set, or screens that show something different than the story assumes. Do
this check for every story that touches existing behaviour. Skip it for pure greenfield stories
without existing code, and say so.

1. **Freshness.** Per repo, read the up-to-date default branch (see *Code freshness*), so already
   merged sibling work is visible. Record the basis (repo, ref, date) for the header.
2. **Trace the user-visible flows the story touches**, from the screen or entry point to where the
   data is stored and back:
   - What does each affected user role **see and do today**? Look at screens, lists, filters,
     statuses, texts, e-mails and exports.
   - Which states and values **actually occur**, and which exist only on paper (defined, but never
     set)?
   - Which **existing data** would the change affect, e.g. records created before the change?
   - Which **other features or teams** read or write the same data?
   - What do **already merged sibling stories** provide or assume?
3. **Budget and focus.** This is the **broad pass**. Stay grep-first and read files in ranges. Use
   up to ~15 file reads. When the story builds on a large existing implementation, use parallel
   read-only subagents, one per flow, that each return a few factual bullets. Stop a thread as soon
   as it no longer changes a business question. Questions that need a deeper look get their own
   focused investigation in Step 4.
4. **Keep only what matters to the PO.** A finding goes into the document only if it is a
   business-visible fact that shapes a question, an AC, a dependency, or the scope. Turn each kept
   finding into a fact in "Today in the system" and, where it raises a decision, into a question.
   Technical consequences go to the parked list.

## Step 3 — Find candidate questions (business lenses only)

Look through these lenses, in this order of typical impact:

1. **Value & intent**: Is the problem real and the outcome measurable? Does the story say *why*?
2. **Scope & split**: Is it bundling several capabilities? Is anything here generic and shared with
   siblings (it should be its own story)? Is "out of scope" explicit? Does it fit a sprint?
3. **Conflicts with today's system** (from Step 2): the story assumes something users don't see
   today, overturns behaviour users rely on, or ignores existing data.
4. **Business-rule conflicts**: Rules that contradict each other or sibling stories. Rules with
   large hidden consequences (e.g. editing shared data, irreversible actions).
5. **Who sees / may do what**: Roles, visibility, and data ownership from the business
   perspective (not the technical authorization implementation).
6. **Term precision**: words the ACs depend on that can mean different user-visible moments,
   e.g. "opened" (the e-mail, the list, or the form?). Ask which moment counts.
7. **User-visible behaviour gaps**: Missing states the *user* would notice: empty, none found,
   many found, previously saved, reopened, cancelled, withdrawn, sent again.
8. **AC testability**: ACs that can't be verified in this story (e.g. "future reuse"), are vague
   ("without noticeable delay"), or describe implementation.
9. **Dependencies & sequencing**: What must exist first, which other team or story owns it, and
   which open decision elsewhere blocks this story.
10. **Developer's input** (Step 1, item 5): every thought that survived the check and needs a PO
    decision.

Note for each candidate which ACs (or ECs / business rules) of this story or of a sibling it refers
to. You will quote them later.

## Step 4 — Deep-dive subagents for questions that need it

Some candidates rest on facts about today's system that the broad pass (Step 2) did not settle. For
those, start a **focused, read-only subagent per candidate question** before you finalize the question. Run them
in parallel.

**Spawn one when** a candidate:
- rests on an **assumption about today's system** that Step 2 did not verify ("existing requests
  have no supplier set", "nobody else uses this status");
- has **options whose consequences depend on what exists**: existing data to migrate, other
  features or teams that read the same data, a sibling story that is already merged;
- states a **contradiction between the story and the code** that must be confirmed before you put
  it in front of the PO;
- comes from the **developer's input** and can only be confirmed or refuted in the code.

**Don't spawn one** for pure value, scope, or wording questions, for hygiene, or when Step 2 already
answered it. Prefer **at most 5** deep-dives per run. Pick the candidates with the highest impact.

**Brief for each subagent** (it has none of your context, so give it everything):
- the candidate question and the exact **assumption or contradiction to verify**;
- the repo(s), the ref to read (`origin/<default>` from Step 2, item 1), and the starting points you
  already found (files, entry points, flows);
- **read-only**, grep-first, about 20 file reads, stop as soon as the assumption is settled;
- **return**: a verdict (confirmed / refuted / partly true), 3–6 factual bullets on what users or
  the business would observe, each with its evidence (file path), and separately any technical
  side findings worth parking.

**Use the results:**
- Confirmed: keep the question and add the fact to "Today in the system".
- Refuted: drop or reframe the question. If it came from the developer's input, record why it was
  dropped.
- Partly true: narrow the question to the part that holds.
- Technical side findings go to the parked list. File paths stay out of the document. They are
  evidence for you only.

## Step 5 — Filter, rank, and set the verdict

- Apply the PO test (rule 2). Move failures to the parked list.
- Merge related candidates into one question.
- Rank by impact and tag each **🔴 Blocker** (can't be built or estimated without the answer),
  **🟡 Should** (changes scope, ACs, or effort), or **⚪ Nice** (clarifies, low effort impact).
- Keep the top 15 at most. Fewer is better when the story allows it.

Derive the **verdict**:
- **Not ready**: at least one 🔴 (unclear value, contradictory rule, missing core decision,
  unresolved prerequisite), or the story is too big and needs a split.
- **Almost**: no 🔴, but three or more 🟡.
- **Ready**: no 🔴 and at most two 🟡. Any number of ⚪ and hygiene items is fine.

**Calibration: PO question vs parked**

| Ask the PO | Park for dev refinement |
|---|---|
| "Editing a reused part's name changes it for every other request that uses it. Is that intended, or should edits stay local to this request?" | "Should the part update and request update run in one transaction?" |
| "Which parts can a supplier find in search: only their own company's, or all plants'?" | "Which index supports fuzzy search on part name?" |
| "Today no request is ever shown as completed. Once this story ships, completed requests and their counts appear for the first time. Should the overview change with it, or in a later story?" | "Which queries and filters depend on the completed state?" |
| "AC10 ('future reuse') can't be verified in this story. Drop it, or move it to the story that reuses the data?" | "How do we prevent double-submit on Continue?" |

## Step 6 — Map the dependencies

From Steps 1–4, list **every other ticket this story depends on or interacts with**. Keep only
three kinds of relation:

| Relation | Meaning |
|---|---|
| ⛔ **Needs first** | A prerequisite: this story can't be built, tested, or released until that ticket is done. |
| ↪️ **Comes after this** | That ticket builds on this one, so this one has to come first. |
| ⚡ **Contradicts** | That ticket says something different about the same behaviour, data, or text. |

For each ticket note its **status** (Done / In progress / To do, and whether its result is already
in the code), **one plain sentence** on what it means for this story, the question it feeds (→ P#),
and whether it is **linked in Jira**. A missing link is also a hygiene item. Overlapping scope is
not a dependency in itself: list it only if it forces an order or contains a contradiction.
Otherwise it belongs in the split suggestion or a question.

If at least two tickets have an order between them, write a **suggested order** as one line, e.g.
`6089 ✅ → 6161 → 6156`.

## Step 7 — Collect hygiene fixes

**Hygiene fixes** are things the PO can fix in the ticket without discussion. Be concrete and
reference the exact item:
- malformed ACs (missing When/Then, multiple behaviours in one AC)
- broken or self-referential cross-references ("same as EC 13" inside EC 13)
- typos that change meaning
- inconsistent terms or user-facing texts for the same thing
- missing links (designs, epic, the dependent tickets from Step 6, Confluence)
- empty template sections (e.g. "Open Questions" left blank)

## Step 8 — Collect parked topics

**Parked for dev refinement** lists technical topics that surfaced but fail the PO test. **Titles
only**, one line each, no options or analysis. They become seeds for `/t2p-TECHNICAL-REFINE`. Include the
technical consequences of the Step 2 and Step 4 findings and the technical thoughts from the
developer's input.

## Step 9 — Write BUSINESS-REFINEMENT.md

Read [business-refinement-template.md](business-refinement-template.md) and write `<spec_directory>/<ticket-id>/BUSINESS-REFINEMENT.md`
exactly in its structure. Follow its *Writing a question* rules and match the quality of its
*Worked example*.

**Re-run on an existing BUSINESS-REFINEMENT.md:** update it in place, keeping IDs and decisions stable (rule 4
of *Editing a document after handover* in the workflow instructions). Also leave the text of
decided questions unchanged, add new thoughts from the developer to "Your input", and refresh the
dependency statuses.

## Step 10 — Check the document

Re-read BUSINESS-REFINEMENT.md against this list. Fix every failure, then check again. Hand over only when
every item passes.

- [ ] **Verbatim quotes.** Compare each quoted AC, EC, or rule with its source text in ISSUE.md
      (or the sibling ticket) character by character. Every question that names an AC by ID quotes it.
- [ ] **Business language.** No class, table, endpoint, file, or framework names in the questions,
      "Today in the system", or "Dependencies".
- [ ] **Questions.** At most 15. Each passes the PO test and has a 3–4 sentence description ending
      in the bold question, *Why it matters*, *Options / suggestion*, and a `Decision:` line.
- [ ] **Developer's input.** Every thought appears exactly once in "Your input", with its
      destination or the reason it was dropped.
- [ ] **Dependencies.** Every ticket has a relation, a status, and a → link. Every ticket marked
      "(not linked)" also appears in the hygiene list.
- [ ] **Verdict.** It matches the severity tags (Step 5).
- [ ] **Re-run only.** Rule 4 of *Editing a document after handover* holds, and decided questions
      keep their text.

## Step 11 — Handoff

In chat, give a **brief** summary only: the verdict, the top 3 questions (one line each), the most
surprising fact from "Today in the system", the most important dependency (if any), what came of
the developer's input (if any; one line), the number of hygiene items, and a link to the file.
Then recommend:

- Send the hygiene list to the PO before the meeting so the meeting can focus on questions.
- During the meeting, fill each question's `Decision:` line.
- Afterwards, for the deep technical pass, run `/t2p-TECHNICAL-REFINE <ticket-id>`. It treats the `P*`
  decisions as settled and starts from the parked topics.

## Step 12 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.

## Discussion mode (rest of the session)

The developer often stays in this chat to discuss the questions before the meeting. BUSINESS-REFINEMENT.md is
then read-only by default: change it only through *Editing a document after handover* in the
workflow instructions. Keep the PO test and business language for every proposed change, and fill
a `**Decision:**` line only when the developer says the PO has decided it.
