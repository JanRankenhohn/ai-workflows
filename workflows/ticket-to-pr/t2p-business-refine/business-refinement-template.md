# BUSINESS-REFINEMENT.md template

Used by `/t2p-BUSINESS-REFINE` in Step 9. The reader of BUSINESS-REFINEMENT.md is the developer, so the document
addresses them as "you" (e.g. the "Your input" section).

## Contents

- Document structure
- Writing a question
- Worked example
- Section rules

## Document structure

```markdown
# Business Refinement: <TICKET-ID> — <Title>

**Verdict:** Ready | Almost | Not ready. <one or two sentences why>
**Epic / siblings checked:** <EPIC-KEY>; <SIBLING-KEYS or "none found">
**Basis:** <repo @ ref (date) per repo scanned, or "no code check: greenfield">

## 1. Story in one paragraph
<Your understanding of the user, the problem, and the outcome. Mark anything inferred.>

## 2. Your input
<Only if the developer gave input. One line per thought: the thought in a few words → where it
went (→ P4 / → fact in "Today in the system" / → dependency / → hygiene / → parked /
dropped: <why>).>

## 3. Today in the system
<3–8 bullets: business-visible facts that shape the questions, scope or ACs. Plain language, no
code names. Cite the question each fact feeds (→ P3). "None relevant" if empty.>

## 4. Dependencies
| Ticket | Relation | Status | What it means for this story | → |
|---|---|---|---|---|
| <KEY> <short title> | ⛔ Needs first / ↪️ Comes after this / ⚡ Contradicts | <status; "in code" if built> | <one plain sentence> | P1 |

**Suggested order:** <KEY ✅ → THIS → KEY> <only if an order exists>
<Mark tickets not linked in Jira with "(not linked)". "None found" if empty.>

## 5. Questions for the PO
### P1 🔴 <short question title>
> **AC15:** "<AC text, copied 1:1 from the story>"
> **<SIBLING-KEY> AC11:** "<AC text, copied 1:1 from the sibling>"

<3–4 plain sentences: the situation, what is unclear or conflicting, and what happens if nobody
decides.> **<The actual question, in one sentence?>**

*Example:* <optional, only when it makes the issue concrete>
- **Why it matters:** <what changes depending on the answer>
- **Options / suggestion:** <candidate answer(s)>
- **Decision:** _(to be filled in the meeting)_

### P2 🟡 ...

## 6. Split suggestion
<Only if the story is too big or bundles generic behaviour. Name the proposed stories and which
ACs/ECs move where.>

## 7. Story hygiene (fix before the meeting, no discussion needed)
- [ ] <AC/EC/section>: <issue> → <suggested fix>

## 8. Parked for dev refinement
- <technical topic title>
```

## Writing a question

The reader should understand the issue completely from the question alone, without the story
open next to it.

- **Quoted ACs first.** If the question refers to ACs, edge cases (ECs), or business rules by ID,
  quote each one **1:1** (same wording, same language, no shortening, no fixing of typos) in a
  block quote between the title and the description. Copy the text from ISSUE.md (or the sibling
  ticket); don't retype it from memory. Label each quote with its ID, and with the ticket key when
  it comes from another story. Leave the block out when the question refers to none.
- **Description: 3–4 sentences.** Say what the story says, what is unclear or conflicting, and
  what would go wrong if nobody decides. Then state the actual question in bold.
- **Plain terms.** For complex issues, explain every concept in everyday words, as if to a
  stakeholder from another department: "a stable link back to the original question" rather than
  "provenance", "the list of meanings everyone agrees on" rather than "canonical schema".
- **Example only when it helps.** Add a short concrete example (a specific part, user, or value)
  only when the issue stays abstract without it. Most questions don't need one.
- **Developer's input** gets a 💭 after the severity tag (`### P4 🟡 💭 ...`) when the question
  came from or was sharpened by it.

## Worked example

**Too terse (avoid):**

```markdown
### P2 🔴 Shared edits in AC4?
Edits to reused parts propagate. Intended?
- **Why it matters:** Scope.
- **Options / suggestion:** Global or local.
```

**Good:**

```markdown
### P2 🔴 Should renaming a reused part change it for everyone?
> **AC4:** "Given a supplier has selected an existing part, When they change the part name and click Continue, Then the part is saved with the new name."

In the request form, a supplier can pick a part that already exists instead of creating a new
one, and AC4 lets them rename it. Today one part can be used in many requests from different
buyers, so the new name would also appear in all those other requests. The story doesn't say
whether that is intended. **Should a rename change the part everywhere, or only in this request?**

*Example:* A supplier renames "Housing 12" to "Housing 12 rev B" in request R-1. Another buyer
who uses the same part in request R-7 then sees the new name without having changed anything.
- **Why it matters:** "Everywhere" is little effort but can surprise other buyers. "Only this
  request" means each request keeps its own copy of the part's details, which is more effort and
  changes how parts are reused.
- **Options / suggestion:** (a) Rename everywhere, and tell the supplier how many other requests
  use the part. (b) Rename only in this request. (c) Don't allow renaming a reused part; the
  supplier creates a new part instead. *Suggestion: (a).*
- **Decision:** _(to be filled in the meeting)_
```

## Section rules

- Number questions `P1`, `P2`, … (prefix `P` so they never collide with `Q` IDs from
  `/t2p-TECHNICAL-REFINE`). Sort them by severity, then impact.
- Leave out "Your input" when the developer gave none, and "Split suggestion" or "Parked for dev
  refinement" when empty. Number the remaining sections consecutively.
- Always keep "Story in one paragraph", "Today in the system", "Dependencies", "Questions for the
  PO" and "Story hygiene" (write "None" if empty).
- Keep facts, dependencies, hygiene, and parked topics compact. The questions take the room they
  need to be understood.
- The `**Decision:**` lines are the source of truth that `/t2p-TECHNICAL-REFINE` and `/t2p-SPEC` read later.
