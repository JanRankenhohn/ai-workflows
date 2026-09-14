# Spec: <ticket-id> — <subtask title>

**Parent ticket:** <ticket-id> — <ticket title>
**Plan:** `<spec_directory>/<ticket-id>/plan.md`
**PR scope:** <1-sentence summary of what this PR delivers>
**Type:** Behavioral | Structural <!-- classification from the design walkthrough -->
**Created:** <date>

> **This is a decision spec, not a blueprint.** Capture what the code can't show on its own —
> the chosen design and _why_, the contracts that cross boundaries, the behaviors that must hold,
> and the non-obvious edge cases. Do NOT enumerate every file and signature; `/t2p-IMPLEMENT`
> re-scans the codebase and decides mechanical detail. If a section doesn't apply, delete it.

## Goal

<2-3 sentences: what this subtask delivers and the user/business outcome behind it. The point of the change — not a file list.>

## Approach & Rationale

<The heart of the spec. Describe the chosen design in prose and, above all, WHY.>

- **Chosen approach:** <the design direction agreed in the walkthrough>
- **Why:** <the reasoning — constraints, existing patterns, trade-offs that drove it>
- **Rejected alternatives:** <options considered and why they lost — omit if none>

## Cross-subtask Contracts

<Only what crosses a boundary — interfaces, models, endpoints, events other subtasks or callers depend on. Signatures in prose, no bodies. Delete this section if the subtask is self-contained.>

### Consumes (from prior subtasks)

- <e.g., "Assumes `IOrderBusiness.Create()` from spec-backend-api.md exists"> — or "None."

### Produces (for later subtasks / callers)

- <e.g., "Exposes `POST /orders` returning `OrderResponseDto`">

## Behaviors

> **Include this section only for a Behavioral subtask** — new/changed observable behavior:
> endpoints, business rules, validation, calculations, state transitions. For a **Structural**
> subtask (refactor, plumbing, DI wiring, config, migration scaffolding) delete this whole
> section; there is nothing observable to specify.
>
> This block is the **binding contract for `/t2p-TEST`**: each `Bn` maps to at least one test.
> Cap it at the **meaningful** cases — happy path + key failures/boundaries. An exhaustive
> permutation matrix belongs in `/t2p-TEST`, not here.

### B1 — <short behavior title>

- **Given** <precondition / state>
- **When** <action / trigger>
- **Then** <observable outcome>

### B2 — <short behavior title>

- **Given** ... **When** ... **Then** ...

## Edge Cases & Risks

<Non-obvious boundary/failure scenarios and their expected handling, plus risks worth flagging. Keep to what isn't already obvious from the Behaviors above.>

| Scenario / risk | Expected handling |
| --------------- | ----------------- |
| <edge case>     | <how to handle>   |

## Touch Points

<Orientation for `/t2p-IMPLEMENT`, NOT a blueprint. A short pointer list of the main files/layers this subtask touches so implementation has a starting map. Max ~8 rows. IMPLEMENT re-scans and owns the mechanical detail.>

| File / area | Role in this change |
| ----------- | ------------------- |
| `<path>`    | <why it's touched>  |

## Migration / Deployment Notes

<DB migrations, config changes, feature flags, deployment steps — omit if none.>

## Checklist

- [ ] Implementation matches the approach above
- [ ] Behaviors (or edge cases, for structural work) are handled
- [ ] No unintended breaking changes to existing contracts
- [ ] Tests written via `/t2p-TEST` (every behavior covered)
- [ ] Reviewed via `/t2p-REVIEW`
