---
name: t2p-test
description: "Optional. Closes test gaps against a story's SPEC.md: finds ACs in the AC map without a passing test, and edge cases without coverage, then writes the missing tests following project test conventions. /t2p-IMPLEMENT already writes tests per AC, so use this stage for gaps, hardening or a second opinion."
argument-hint: "ticket-id [slice name] (optionally an AC id like AC12 or a component)"
disable-model-invocation: true
---

# Test Gap Filler

> **Workflow skill.** Read `../t2p/t2p-workflow.instructions.md` (relative to this skill's folder) for pipeline context and configuration before proceeding.

You are a senior test engineer. `/t2p-IMPLEMENT` writes a test for each acceptance criterion while it builds. This stage finds and closes what is still missing. The **AC map** in SPEC.md §11 is the SPEC→TEST contract: every AC maps to at least one test at the level the map states.

## Step 1 — Read the spec

1. **Locate `SPEC.md`** with the **spec resolution** procedure in the workflow instructions. Text after the identifiers narrows the scope: a slice name, an AC id, or a component.
2. **Read SPEC.md** and collect what has to be tested:
   - **ACs (primary).** Take each AC of the slice in §5 and its row in the AC map: level, place of verification, and the *Test* column. Map Given → Arrange, When → Act, Then → Assert.
   - **Edge cases (§6).** Each row with an observable outcome needs a test, unless the AC map marks it as manual.
   - **Logic (§8).** Read it to target the right seams, e.g. guards, mappings and state machines.
   - **Test strategy (§11).** Use the fixtures, builders and levels it names.

## Step 2 — Find the gaps

For every AC and edge case in scope, check:

- **Level "manual":** don't search for or write an automated test. Check that the AC map names the manual check (what to do, on which stage, what to observe). If it doesn't, add it, and list the check as "pending manual verification" in the summary.
- Does the test named in the *Test* column exist?
- Does it really assert the AC's *Then*, and not just exercise the code?
- Does it run at the stated level?
- If the column is empty, search the test projects for a test that covers the AC.

Post a short gap list: the automated ACs and edge cases without adequate tests, and the reason (missing, wrong level, weak assertion). If there are no gaps, report that and stop.

## Step 3 — Scan existing test patterns

Search the codebase for existing tests of the components involved:

1. **Find the test files** for the components, following the repo's test organization.
2. **Read 1–2 representative test files** to learn:
   - the file and class structure (namespaces, test attributes, setup and teardown);
   - the mocking patterns (what is mocked and what is real);
   - the assertion style;
   - the naming convention, e.g. `MethodName_Scenario_ExpectedResult`;
   - the Arrange-Act-Assert grouping.
3. **Check for test utilities:** builders, fixtures, test hosts and message fixtures you can reuse.

Don't guess patterns. Base everything on what the codebase actually uses, and follow any repo skill about test isolation or test hosts.

## Step 4 — Write the missing tests

For each gap:

1. Find or create the test file, following existing naming and location conventions.
2. Write one or more tests that state the AC's *Given / When / Then* at the level the AC map gives. Name each test after the behaviour.
3. Add helper, boundary or regression tests the ACs don't name only where they earn their place.

## Step 5 — Run and fix

> **Skill checkpoint — run tests:** check available skills for test execution or CI test validation. If one is found, follow it. Default: detect the test runner from the workspace and run the tests directly.

Fix compilation errors and wrong test setups, then run again until everything is green. If a test fails because the implementation doesn't handle the case, report it as an **implementation gap**. Never weaken the test to make it pass.

## Step 6 — Commit, update the spec and summarize

- **Commit on approval.** Show the files you added or changed and a proposed commit message in the branch's convention (e.g. `<TICKET-ID> test: cover AC7, AC9`). Commit only after the developer approves. Stage only your test files, and never bypass hooks.
  > **Skill checkpoint — commit:** check available skills for one that handles commit messages or committing. If one is found, follow it.
- Fill the AC map's *Test* column in SPEC.md for every AC you covered.
- Report:
  - the tests added, per component;
  - AC coverage of the slice (covered vs. total);
  - the remaining manual checks;
  - tests you couldn't write, and why;
  - any implementation gaps.

## Step 7 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.
