---
name: t2p-jira
description: "Fetch a Jira ticket (plus parent/epic, subtasks, and linked issues) and persist it as a local ISSUE.md snapshot in the ticket's spec folder, so later stages reuse it instead of re-fetching. Run proactively to create or refresh the snapshot."
argument-hint: "ticket-id"
disable-model-invocation: true
---

# Fetch & Persist Ticket (ISSUE.md)

> **Workflow skill.** Read `../t2p/t2p-workflow.instructions.md` (relative to this skill's folder) for pipeline context and configuration before proceeding.

Fetches a Jira ticket and its surrounding context **once** and persists it as `<spec_directory>/<ticket-id>/ISSUE.md`, so `/t2p-BUSINESS-REFINE`, `/t2p-TECHNICAL-REFINE`, `/t2p-EXPLORE`, `/t2p-GRILL`, and `/t2p-SPEC` reuse the snapshot instead of re-fetching. Those stages invoke this procedure automatically when `ISSUE.md` is missing; run it directly to **create or refresh** the snapshot.

## Step 1 — Resolve the ticket ID and target path

Take the ticket ID verbatim from the argument (see the ticket-ID parsing convention in the workflow instructions — never split at underscores/hyphens). The target file is `<spec_directory>/<ticket-id>/ISSUE.md` (use the lowercase ticket ID for the directory, matching the other artifacts).

## Step 2 — Check for an existing snapshot

Read `<spec_directory>/<ticket-id>/ISSUE.md` if it exists.

- **If it exists and this prompt was invoked automatically by another stage:** do nothing further — the caller already has what it needs. Stop here.
- **If it exists and the user invoked `/t2p-JIRA` directly:** this is a refresh. Re-fetch (Step 3) and overwrite, preserving any `## Notes` section the user may have added by hand.
- **If it does not exist:** proceed to fetch and create it.

## Step 3 — Fetch ticket context

If Jira MCP is configured (`t2p-config.yaml` → `mcp_servers.jira.enabled: true`), use the tools of the MCP server named in `mcp_servers.jira.name` to fetch all of the following:

- **Main ticket** (`<ticket-id>`): `summary`, `status`, `description`, `issuetype`, `priority`, `assignee`, `labels`, `parent`, and acceptance criteria (from the description or a dedicated field if present).
- **Parent / epic** — if the main ticket has a `parent` (or epic link), fetch it (`summary`, `status`, `description`, `issuetype`) to capture the broader goal the story serves.
- **Subtasks** (JQL `parent = "<ticket-id>"`): `summary`, `status`, `description`, `issuetype`, `priority`, `assignee`.
- **Linked issues** (JQL `issuekey in linkedIssues("<ticket-id>")`): `summary`, `status`, `description`, `issuetype`, and the link type (blocks, relates to, etc.).

If a fetch for related items returns nothing, record that section as empty — do not fail.

**JQL quoting:** Always quote issue key values in JQL (e.g., `parent = "PROJ-123"`, not `parent = PROJ-123`). Project keys containing underscores or other special characters break unquoted JQL parsing.

**If Jira is unavailable or disabled:** ask the user (using your ask-questions tool) to paste the ticket details — at minimum title, description, and acceptance criteria; optionally subtasks, parent goal, and linked issues. Persist whatever the user provides. Do not block on missing related items.

## Step 4 — Write ISSUE.md

Create/overwrite `<spec_directory>/<ticket-id>/ISSUE.md` using this structure. Omit sections that genuinely have no content (except the header and Description, which are always present).

```markdown
# Issue: <TICKET-ID> — <Title>

**Ticket:** <ticket-id>
**Type:** <issue type>
**Status:** <status>
**Priority:** <priority>
**Assignee:** <assignee>
**Labels:** <comma-separated labels>
**URL:** <jira ticket URL, if known>
**Source:** Jira (fetched <ISO date>) via /t2p-JIRA  <!-- or "Pasted by user via /t2p-JIRA" -->

## Description

<Full ticket description, preserved faithfully. Do not summarize away detail.>

## Acceptance Criteria

<Acceptance criteria / Definition of Done, if present.>

## Parent / Epic

**<parent-id> — <parent title>** (<type>, <status>)

<Short statement of the broader goal this story serves. 1–3 sentences.>

## Subtasks

### <subtask-id> — <title> (<status>)

<Subtask description.>

## Linked Issues

### <link type> — <issue-id>: <title> (<status>)

<Short description and why it's relevant (dependency, related work, etc.).>

## Notes

<Reserved for developer-added context. Preserved across refreshes.>
```

Rules:

- **Faithful, not summarized.** Preserve the ticket's own wording for description and acceptance criteria — later stages reason over this text as if it were the ticket itself.
- **Capture relationships.** The value of this file over a raw fetch is the consolidated parent/subtask/linked context in one place.
- **Preserve `## Notes`** on refresh — never overwrite developer-authored notes.

## Step 5 — Handoff

Briefly confirm what was written (ticket title, counts of subtasks and linked issues) and the file path. Then recommend the next stage the user is likely headed to — typically _"Run `/t2p-BUSINESS-REFINE <ticket-id>`"_ (story not yet refined with the PO), _"Run `/t2p-TECHNICAL-REFINE <ticket-id>`"_ (fuzzy story), _"Run `/t2p-EXPLORE <ticket-id>`"_ (unfamiliar code), or _"Run `/t2p-SPEC <ticket-id>`"_ (refined story).

## Step 6 — Self-reflection

Follow the self-reflection process defined in `t2p-workflow.instructions.md`.
