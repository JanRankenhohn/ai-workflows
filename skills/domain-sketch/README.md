# 🗺️ domain-sketch

A Socratic **requirements-discovery** skill for the very start of a project — before there's a ticket, before there's a customer telling you what to build, before there's any code to react to.

```
domain-sketch  →  /t2p-EXPLORE  →  /t2p-PLAN  →  …
(divergent)       (convergent)
```

## What it does

It runs an interactive, **one-question-at-a-time** session that pulls a *provisional* concept map out of your head — the entities in your domain, how they relate, and (crucially) how sure you are about each. It captures this live in a `DOMAIN-SKETCH.md` where every concept and relationship is tagged **solid**, **tentative**, or **? contested**.

The fuzzy parts stay visibly fuzzy on purpose. The dashed lines and `?` markers *are* your refinement-meeting agenda.

## Why it's separate from `/t2p-EXPLORE`

| | domain-sketch | /t2p-EXPLORE |
|---|---|---|
| Direction | **Divergent** — what concepts even exist? | **Convergent** — pin the terminology |
| Needs a ticket? | No | Yes (or pasted details) |
| Needs code to read? | No (greenfield is the norm) | Yes (cross-references the codebase) |
| Output | Provisional `DOMAIN-SKETCH.md` | Hardened `CONTEXT.md` glossary |

`DOMAIN-SKETCH.md` seeds EXPLORE: its solid/tentative concepts become the starting glossary, and its `?` contested items become EXPLORE's grilling agenda.

## Design guarantee: it won't invent your product

The skill's prime directive is **extract, don't invent.** Its default stance is Socratic — it asks the question that gets *you* to name the concept. It only proposes candidate framings when you're genuinely stuck, and even then every proposal is labelled as its suggestion and is never written into the sketch until you accept or edit it.

## When to use it

- Greenfield projects with fuzzy requirements and no customer input (e.g. figuring out what you actually want to build).
- Any time you need to make the *shape* of a fuzzy problem legible before planning.

Not for: well-understood domains, or work that already has a concrete ticket — start at `/t2p-EXPLORE` or `/t2p-PLAN` for those.

## Install

Installs to your user skills folder so it's available in every project:

```bash
../../install-skills.sh          # from this folder
# or from repo root:
./install-skills.sh
```

The artifact it produces (`DOMAIN-SKETCH.md`) is saved wherever your notes or specs live — the session asks if it's unclear.
