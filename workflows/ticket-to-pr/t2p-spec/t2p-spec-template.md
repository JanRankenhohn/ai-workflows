# Spec: <TICKET-ID> — <outcome-oriented title>

**Ticket:** <ticket-id> · **Status:** Ready for implementation | Blocked by <O-ids>
**Sources:** ISSUE.md (<date>) · BUSINESS-REFINEMENT.md · TECHNICAL-REFINEMENT.md (decisions as of <date>) · CONTEXT.md · LANDSCAPE.md · <extra tickets / developer notes> <!-- only those that exist -->
**Code basis:** <repo> @ `<ref>` (<date>) <!-- one per target repo; the ref actually scanned -->
**Persona:** <agent(s), or "architect only"> · **Date:** <date>

> **How to read this spec.** It is the single, binding input for `/t2p-IMPLEMENT`.
> - **Fixed:** behaviour (§4–§6) and the decisions, logic and contracts (§7–§9). Change them only through the deviation protocol, and update this spec when they change.
> - **Source tags:** every item carries one in parentheses: `(ISSUE AC3)` original story, `(P1)` business refinement, `(Q12)` dev refinement, `(CONTEXT)` glossary or ADR, `(S2)` decided while writing this spec (see *Session decisions* in §13), `[added] (S4)` new scope approved in that session. §13 maps every source item to its place here.

<!--
Writing rules (delete this comment in the output):
- Fill every section; write "None" rather than dropping one, except §14 and Implementation Notes.
- No restating between sections: cite ids (R3, AC7, D2) instead.
- Real names for existing code (verified on the code basis). New pieces by responsibility,
  unless a decision fixes their public name (API field, enum value, event, persisted field).
- No method bodies, private names, file-by-file prose or step plans.
-->

## 1. Summary

> **As** <user role, from the original story>,
> **I want** <capability>,
> **so that** <benefit>.

**Today:** <2–4 sentences on the status quo, as verified in the code. Name the facts that make this change necessary or bigger than it looks, e.g. "nothing ever sets X today".>

**This story:** <2–4 sentences on what changes, in domain terms.>

## 2. Scope

**In scope**

- <capability> (<source>)

**Out of scope**

- <exclusion> — <why, or where it goes instead> (<source>)

**Deferred by decision**

- <item> — <the decision that deferred it, and the follow-up story if one exists> (<source>)

## 3. Vocabulary

| Term | Meaning | Also called (in the sources) |
| ---- | ------- | ---------------------------- |
| <binding term> | <one-line definition> | <story or linked-ticket synonyms, which this spec never uses> |

## 4. Behaviour rules

<Group under bold sub-headings by theme. Number continuously (R1, R2, …) so every rule has a stable id. One rule per bullet, stated as a fact, with its source tag. Mark normal-but-surprising outcomes explicitly.>

**<Theme>**

- **R1** — <rule> (<source>)

## 5. Acceptance criteria

<Given / When / Then, grouped like §4, numbered continuously. Each one is observable: starting state, trigger, and a result someone can check. One behaviour per AC. Tag where it came from, e.g. `(ISSUE AC2, reworded by Q18)`, `(RF-AC-c)`, `(Q24)`. End with a short **Quality** group if test or demo obligations exist.>

**<Theme>**

- **AC1:** **Given** <state>, **when** <trigger>, **then** <observable result>. (<source>)

## 6. Edge cases

| Case | Expected behaviour | Source |
| ---- | ------------------ | ------ |
| <case> | <decided outcome; cite R/AC> | <source> |

## 7. Architecture

### 7.1 Overview

<3–6 sentences: which components change, where the new behaviour plugs in, and which existing feature it follows (the precedent). Add a small target data flow or component diagram showing who triggers each change and where it is stored.>

```
<target flow, e.g. trigger → component → store → reader>
```

### 7.2 Decisions

### D1 — <the question, e.g. "Is the status stored or derived on read?">

- **Decided by:** <Q12 | P2 | ADR-3 | S3 (this session) | S5: delegated to the spec author>
- **Choice:** <what was chosen, in terms of this codebase>
- **Alternatives rejected:** <option> — <why it lost>; <option> — <why it lost>
- **Commits the implementation to:** <consequences: what must exist and what becomes harder later>
- **Serves:** <R/AC ids>

### D2 — …

### 7.3 Settled by convention or precedent

| Point | Settled by |
| ----- | ---------- |
| <e.g. "Status writes go through the domain entity, not the repository"> | <repo guidance / precedent `path`> |

## 8. Logic to add or change

<Per area or component: what has to exist afterwards, as responsibilities, rules and tables. Use real names for existing code. Put state machines, mappings and guards in tables. No bodies, no step order.>

### <Area> — `<existing component or project>`

- <responsibility or logic> (D1, R4)

| <input / signal> | <resulting state / action> |
| ---------------- | -------------------------- |
| <value> | <value> |

## 9. Contracts and data model

### API and events

```text
<METHOD> <route> → <ResponseType>   // <what changes; status codes that matter>
```

### Application / domain

```<language>
// <existing file path, or "new: <responsibility>">
<new or changed signatures and shapes only>
```

### Data model

| Entity / table | Change | Migration note |
| -------------- | ------ | -------------- |
| <entity> | <added field / index / table> | <how existing rows are handled; the repo's migration convention> |

### Consumers affected

| Contract | Consumer | Impact |
| -------- | -------- | ------ |
| <contract> | <frontend / other service / report> | <breaking? what must change with it> |

## 10. Delivery

| Slice | Ticket | Scope | ACs | Decisions | Depends on |
| ----- | ------ | ----- | --- | --------- | ---------- |
| <one slice by default> | <subtask id, or the story id> | <what this PR delivers> | <AC ids> | <D ids> | <slice or prerequisite story; "merged" or "open"> |

<Prerequisites, rollout or feature-flag notes, and manual steps (configuration, data fixes). Write "None" if there are none.>

## 11. Verification

**Test strategy:** <which levels prove what: unit for domain rules, integration against a real database or messaging for persistence or events, component for UI, manual checks on a test stage. Name the fixtures, builders or test hosts to reuse. Note fixture corrections if the sources call for them.>

**AC map:** the SPEC→TEST contract. `/t2p-IMPLEMENT` writes the tests and fills in the *Test* column.

| AC | Verified at | Level | Slice | Test |
| -- | ----------- | ----- | ----- | ---- |
| AC1 | <component or contract> | unit · integration · API · component · e2e · manual | <slice> | |

## 12. Risks, assumptions and open questions

**Assumptions**

| # | Assumption | If wrong | Source |
| - | ---------- | -------- | ------ |
| A1 | <statement> | <concrete consequence; how to verify cheaply> | <source> |

**Technical risks**

| # | Risk | Mitigation |
| - | ---- | ---------- |
| T1 | <e.g. a large query gets expensive> | <e.g. check the generated SQL early> |

**Open questions** (only what is genuinely undecided)

| # | Question | Blocks | Needed by |
| - | -------- | ------ | --------- |
| O1 | <question; leading candidate answer> | <R/AC/D/slice> | Implementation · **Before release** |

**Known limitations (accepted)**

- <limitation> — <why it is tolerable> (<source>)

## Implementation latitude

- **Free:** <what the implementer decides alone, e.g. query structure inside the repository, as long as D1 holds; private names; file layout>
- **Fixed:** everything in §4–§9.

## 13. Source trace

Every atomic item of every source, and where it went. The *Status* column takes exactly one of these values:

- **Carried:** taken over as written.
- **Reworded:** taken over with wording changed by a decision; the *By* column names the decision.
- **Superseded:** replaced by a decision that is higher in the precedence order; the *By* column names it.
- **Decided:** a decision from the sources, applied in this spec.
- **Deferred:** postponed by a decision; the *By* column names it.
- **Out of scope:** excluded; the *By* column names the source that excludes it.
- **Not applicable:** say why in *Summary*.
- **Added:** new scope without an earlier source; the *By* column names the approving session decision.

| Source item | Summary | Status | By | Spec |
| ----------- | ------- | ------ | -- | ---- |
| ISSUE AC1 | <one line> | Carried | — | AC1 |
| ISSUE AC8 | <one line> | Superseded | Q19 | R2, AC2 |
| Q15 | <one line> | Decided | — | D3, §9 |
| <new item> | <one line> | Added | S4 | R16 |

**Session decisions** (made while writing this spec; precedence level 1)

| Id | Question | Answer (verbatim) | Used in |
| -- | -------- | ----------------- | ------- |
| S1 | <question asked> | <the developer's answer> | <D/R/AC ids> |

## 14. Ticket update suggestions

<Wording in the Jira ticket or in linked tickets that is now stale or contradicts this spec, with the proposed new text. Omit the section if there is none.>

## Implementation Notes

<Appended by `/t2p-IMPLEMENT` when a decision or contract changes during implementation: `- **D3, step 4:** changed X to Y because …`. Leave the section out until there is something to record.>
