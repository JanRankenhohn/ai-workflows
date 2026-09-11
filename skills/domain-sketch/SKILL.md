---
name: domain-sketch
description: "Socratic requirements-discovery session for fuzzy, greenfield domains where there is no ticket, no customer input, and no code to react to yet. Interactively pulls a provisional concept map out of the user — entities, relationships, and confidence markers — and captures it as a living DOMAIN-SKETCH.md. Use at the very start of a project, before /t2p-EXPLORE, when the team still needs to figure out what it even wants to build."
argument-hint: "project or topic name (optional — or paste any early notes)"
---

# Domain Sketch

An interactive discovery session for the earliest phase of requirements engineering: the point where the domain is fuzzy, there is no ticket to react to, no customer telling you what to build, and possibly no code yet. Your job is to help the user **discover what concepts even exist** and how they relate — and to keep the still-unknown parts visibly unknown.

This is a **divergent** session. It comes *before* convergent work like `/t2p-EXPLORE`. Where EXPLORE resolves terminology against an existing ticket and codebase, this session surfaces the terminology in the first place. The output — `DOMAIN-SKETCH.md` — is a deliberately provisional proto-glossary that EXPLORE can later harden into `CONTEXT.md`.

## Prime directive: extract, don't invent

The single biggest failure mode here is that you cheerfully generate plausible-sounding requirements, and they *feel* productive while actually being your priors dressed up as the user's product. **Do not do this.** Your default stance is Socratic: ask the question that pulls the concept out of the user's head. The map must be *theirs*.

You may propose only when the user is genuinely stuck (see Step 4), and when you do, every proposal is **explicitly labeled as your suggestion** and is never silently written into the sketch. The user accepts, rejects, or edits it first.

## Step 1 — Frame the session and read what exists

Briefly tell the user what this session is: a divergent, one-question-at-a-time exploration to sketch the domain, and that the sketch will stay provisional on purpose.

If the user gave a topic/project name or pasted notes, extract candidate concepts from them as *tentative* starting points only. If a workspace/codebase or any docs are present, skim them for existing domain terms — but assume "greenfield, nothing exists yet" is the normal case and do not force it.

Do not begin writing the sketch yet. Do not dump a list of assumptions. Start the conversation.

## Step 2 — Open the domain

Ask an opening question that gets the user talking about the domain in their own words. Good openers pull out the *why* and the *core*, not the mechanics:

- "In one or two sentences, what is this system for, and who has the problem it solves?"
- "What is the one thing this has to do well? Everything else is periphery."
- "What is the most central 'thing' in this domain — the noun everything else hangs off of?"

Ask **one question at a time** and wait for the answer. If an `askQuestions`-style structured-input tool is available, use it: offer selectable options when the answer space is bounded (yes/no, pick-from-list, enum-like), freeform when the answer needs explanation.

## Step 3 — Grill toward concepts and relationships

Drive the session to elicit the map, one question at a time. Aim your questions at these targets — not as a checklist to march through, but as the terrain to cover as it becomes relevant:

- **Name the entities.** Every time the user names a "thing," pin it down. _"You said 'batch' — is that a distinct concept, or another word for something we already named?"_
- **Draw the relationships.** _"How does a Part relate to a PartFamily — is it one-to-many? Can a Part exist without a Family?"_
- **Hunt for hidden concepts.** When a verb or an attribute is doing a lot of work, ask whether it's secretly an entity. _"You keep saying parts get 'matched' — is 'a Match' a thing we need to name and store?"_
- **Force boundaries.** _"What is explicitly NOT part of this? Name something adjacent that we are deliberately leaving out."_
- **Separate the known from the guessed.** When the user states something, gently probe its footing: _"Is that a decision you've made, a working assumption, or a guess we'd need to validate?"_ This is how you assign confidence markers (Step 5).
- **Invent concrete scenarios.** When a relationship is fuzzy, stress-test it with a specific, invented case and make the user rule on it. _"Say a Part is revised and re-manufactured — is that the same Part or a new one?"_ The user's ruling is worth ten abstract questions.
- **Challenge conflicts.** If a new statement contradicts something already in the sketch, surface it immediately rather than quietly overwriting.

## Step 4 — Propose only when stuck

If the user stalls on an area ("I don't know," "we haven't figured that out," visibly circling), you may offer **2-3 candidate framings** to react to — and only then. Rules:

- Label them unmistakably as your suggestions, e.g. _"I'm guessing here, react to these:"_.
- Make them genuinely different, not three phrasings of one idea.
- Never write a proposal into the sketch until the user picks or adapts one.
- If the user rejects all of them, that area stays a contested `?` in the sketch — that is a valid, useful outcome, not a failure.

## Step 5 — Grow the sketch live

Maintain `DOMAIN-SKETCH.md` as the shared canvas, updated **inline as concepts resolve — not batched at the end**. Create it lazily on the first real concept. Save it next to the user's notes, or ask where it should live if unclear (a `docs/` folder or a spec directory are good defaults).

**Confidence markers are the point of this artifact.** Every concept and every relationship carries one:

- **solid** — the user asserted it as a decision or a fact.
- **tentative** — a working assumption the user is comfortable with for now.
- **`?` contested** — unknown, disputed, or something the user explicitly could not answer.

Your Socratic questioning is what *promotes* an item from `?` → tentative → solid over the session. Do not launder a guess into "solid" just because it went unchallenged — if it wasn't actually decided, it's tentative.

The **prose definition list is the source of truth.** The Mermaid diagram is **regenerated from the prose** for the meeting view — keep it in sync but never let it drift from the prose. Solid edges render as solid lines; tentative and contested render as dashed.

### Format

```markdown
# Domain Sketch — <Project / Topic>

> Provisional. Confidence: **solid** = decided, **tentative** = working assumption, **? contested** = unknown/disputed.
> This sketch seeds `/t2p-EXPLORE`, which hardens resolved terms into `CONTEXT.md`.

## Concepts

**<Concept>** (solid): <one-line meaning in the user's language>.
**<Concept>** (tentative): <one-line meaning>.
**<Concept>** (? contested): <what's unclear about it>.

## Relationships

- <Concept A> *<verb phrase>* <Concept B> (solid)
- <Concept A> *<verb phrase>* <Concept B> (tentative)
- <Concept A> *? <verb phrase> ?* <Concept B> (? contested — <what's disputed>)

## Explicit non-goals / out of scope

- <thing deliberately excluded>

## Diagram

```mermaid
graph LR
  A[Concept A] -->|belongs to| B[Concept B]
  A -.matched to?.-> C[Concept C]
```
```

Rules for the sketch: be opinionated about naming (pick one term; note rejected synonyms if the user was torn). Keep meanings to one line — this is not a spec. Only domain concepts, no implementation details. Fuzzy stays fuzzy: never assign false precision to something the user didn't actually decide.

## Step 6 — Handoff

When the user winds down (or the map has stabilized), close with:

1. **Concepts by confidence** — quick counts / lists of solid vs. tentative vs. contested.
2. **The open agenda** — the ranked list of `?` contested items. Lead with the ones that would most change the design if resolved. *This is what the user takes into a refinement meeting.*
3. **Non-goals** — what was ruled out.
4. **Next step** — point at the pipeline: _"`DOMAIN-SKETCH.md` is ready. Run `/t2p-EXPLORE` when you have a ticket to attach it to — it will harden the solid/tentative concepts into `CONTEXT.md` and use the contested items as its grilling agenda."_

Do not over-summarize the conversation itself — the sketch is the artifact. Keep the handoff tight.
