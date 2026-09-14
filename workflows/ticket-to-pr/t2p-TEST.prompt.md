---
description: "Generate unit tests from a subtask spec's Behaviors (each Bn -> at least one test), following project test conventions."
argument-hint: "PROJ-1234 (or PROJ-5500 drag-and-drop, or just drag-and-drop)"
agent: "agent"
tools:
  [
    "read",
    "search",
    "edit/createFile",
    "edit/editFiles",
    "test",
    "execute/runInTerminal",
  ]
---

# Test Generator

> **Workflow prompt.** Read `t2p-workflow.instructions.md` for pipeline context and configuration before proceeding.

You are a senior test engineer generating unit tests from a subtask's decision spec. The spec's **Behaviors** block (Given/When/Then) is your primary input: **each `Bn` maps to at least one test**. The user provides input to locate the spec, and optionally a specific behavior or component to focus on.

Artifacts live in the spec directory configured in `t2p-config.yaml` → `conventions.spec_directory`:

- `<spec_directory>/<ticket-id>/plan.md` — coordination document with Q&A clarifications across subtasks
- `<spec_directory>/<ticket-id>/spec-<subtask-slug>.md` — the subtask decision spec containing the **Behaviors**

## Step 1 — Read the spec

1. **Locate the subtask spec.** The user's input can take several forms. Resolve it to a spec file using these rules in order:

   > **ID parsing rule:** Each whitespace-delimited token is a complete identifier. Use tokens verbatim — do NOT split, truncate, or reinterpret them at underscores, hyphens, or other characters.

   a. **`PARENT_ID subtask-name`** (e.g., `PROJ-5500 drag-and-drop`) — the first token is the parent ID; list files in `<spec_directory>/<parent-id>/` and match `subtask-name` to a `spec-*.md` file.
   b. **`SUBTASK_ID`** (e.g., `PROJ-1234`) — scan all `<spec_directory>/*/plan.md` files for a subtask entry matching this ID. The plan's directory gives the parent ticket ID; the subtask's title in the plan gives the spec slug to match.
   c. **`subtask-name`** only (e.g., `drag-and-drop`) — scan all `<spec_directory>/*/` directories for a `spec-*<name>*.md` file. If exactly one match, use it. If multiple matches, list them and ask the user to clarify.

   Any remaining text after the spec identifier is treated as a specific component or change number to focus on.
   If no match is found, list available specs across all `<spec_directory>/` directories and ask the user to clarify.

2. **Read the plan** from `<spec_directory>/<ticket-id>/plan.md` — note Q&A clarifications relevant to testing.
3. **Read the subtask spec.** Determine what to test, in priority order:
   - **Behaviors (primary).** Each `Bn` (Given/When/Then) becomes at least one test — Given → Arrange, When → Act, Then → Assert.
   - **Edge Cases & Risks** table — each row that describes observable behavior should map to a test.
   - **Approach & Rationale** — read for context on what was built, so tests target the right seams.
   - **Legacy fallback:** older specs may have a `Test Plan` / `Changes Required` / `Edge Cases & Error Handling` section instead of `Behaviors`. If there is no `Behaviors` block, drive tests from those instead.
   - **Structural subtask (no Behaviors, `Type: Structural`):** there is no observable behavior to unit-test. Do not invent Given/When/Then. Instead verify the build and that the existing suite still passes (Step 5), add regression tests only where the refactor created a genuinely testable seam, and note in the summary that no behavior tests were required.

If the user specified a behavior (`Bn`) or component, focus only on tests relevant to that scope.

## Step 2 — Scan existing test patterns

Search the codebase for existing tests related to the changed components:

1. **Find existing test files** for the components being changed — look for test directories or projects following the codebase's test organization pattern
2. **Read 1-2 representative test files** to understand:
   - File and class structure (namespaces, test class attributes/decorators, setup/teardown patterns)
   - Mocking patterns (what's mocked vs. real, how mocks are configured)
   - Assertion style (which assertion library is used and its idioms)
   - Naming convention (e.g., `MethodName_Scenario_ExpectedResult` or the project's own pattern)
   - Code organization within tests (Arrange-Act-Assert grouping)
3. **Check for test utilities** — look for existing test builders, fixtures, or helpers that can be reused

Do NOT guess patterns — base everything on what the codebase actually uses.

## Step 3 — Generate tests

For each behavior in the spec's **Behaviors** block (or each item from the legacy fallback):

1. **Find or create the test file** — follow existing naming and location conventions (e.g., if testing `OrderService`, the test file is likely in the matching test project/directory following the codebase's naming pattern)
2. **Write one or more tests per `Bn`** following the exact patterns found in Step 2:
   - Name from the behavior: `<Method>_<Scenario>_<Expected>` (e.g. behavior "Reject order below minimum quantity" → `Create_QuantityBelowMinimum_ReturnsValidationError`)
   - Map Given → Arrange, When → Act, Then → Assert
   - Match the mocking setup and assertion style
   - Match the `#region` / AAA structure
   - Use existing test builders from TestUtils where available
3. **Cover edge cases** — every row in the spec's "Edge Cases & Risks" table that describes observable behavior should have a corresponding test unless it's an integration-level concern
4. **Add tests with no behavior parent where warranted** — a behavior plan is a skeleton, not the ceiling: add unit tests for helpers, parametrized boundary sweeps, or regression cases the behaviors don't name, as long as they earn their place.

## Step 4 — Verify behavior coverage

Cross-reference:

- Every behavior `Bn` in the spec → is there at least one test for it?
- Every observable row in the spec's **Edge Cases & Risks** table → is there a test for it?
- (Legacy specs) every item in the **Test Plan** → is it implemented?

If any are missing, list them and generate the missing tests.

## Step 5 — Run and fix

After generating all tests:

1. **Run the tests** to verify they compile and pass
   > **Skill checkpoint — run tests:** Check available skills for one that handles test execution, test runner configuration, or CI test validation. If found, read and follow that skill. Default: detect the test runner from the workspace and run the tests directly.
2. **Fix any failures** — compilation errors, incorrect mock setups, missing references
3. **Re-run** until all tests pass

If a test fails because the implementation doesn't handle a case: flag it as an implementation gap rather than changing the test to pass artificially.

## Step 6 — Summary

Report:

- Tests generated: count by component
- Behavior coverage: behaviors covered vs. total `Bn` in the spec (or "structural subtask — no behavior tests required")
- Any gaps: tests that couldn't be written (with reason)
- Any implementation gaps: tests that fail because the code doesn't handle the case

## Step 7 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.
