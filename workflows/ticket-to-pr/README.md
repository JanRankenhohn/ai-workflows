# 🎫 ticket-to-pr

A structured AI development workflow, shipped as portable **Agent Skills** (VS Code / GitHub Copilot, Claude Code, Cursor, ...), that takes you from a Jira ticket to a pull request — with refinement preparation, specification, implementation, testing, and review stages.

```
[/t2p-JIRA] → [/t2p-BUSINESS-REFINE] → [/t2p-TECHNICAL-REFINE] → [/t2p-EXPLORE] → [/t2p-GRILL] → /t2p-SPEC → /t2p-IMPLEMENT → [/t2p-TEST] → /t2p-REVIEW → /t2p-CREATE-PR
```

Each stage runs in its own chat session with developer review between stages. Stage names are written in caps throughout the docs; the actual skill command is lowercase (e.g. `/t2p-spec`).

- 🎫 **Fetch once, reuse everywhere** — `/t2p-JIRA` pulls the ticket plus its parent/epic, subtasks, and linked issues into a local `ISSUE.md` snapshot. Every stage up to `/t2p-SPEC` reads that snapshot instead of re-hitting Jira on every run — and creates it automatically the first time it's needed.

- 🧑‍💼 **Business refinement** (optional) — before the story is discussed with the PO, the AI checks it against how the system works today (optionally starting from your own first thoughts, and sending subagents to dig deeper where a question depends on the code) and hands you a `BUSINESS-REFINEMENT.md`: a readiness verdict, at most 15 PO-answerable questions explained in plain words with the referenced ACs quoted verbatim, the facts about today's system that shape them, the dependencies on other tickets, and hygiene fixes the PO can apply without discussion.
- 🔍 **Technical pre-refinement** (optional) — the AI analyzes the story above the code level (quality, ambiguity, edge cases, architecture, ecosystem impact), sending subagents to dig into the code where a question depends on it, and produces a meeting-ready `TECHNICAL-REFINEMENT.md`. It runs on its own or after any other stage, building on BUSINESS-REFINEMENT decisions, `LANDSCAPE.md` and `CONTEXT.md` when they exist. No live Q&A — it hands you a discussion agenda. Its analyst persona ships with the skill (`t2p-technical-refine/technical-refinement-persona.md`).
- 🗺️ **Code exploration** (optional) — an interactive, hop-by-hop walkthrough of how the relevant code works **today**, following the real data flow from entry point deeper into the system, so you build a deep mental model of the status quo. The AI _teaches_ you the code. Chat-first with clickable file links and focused excerpts; an optional condensed `LANDSCAPE.md` at the end. Uses a swappable agent persona (`explore.persona_agent`).
- 🧠 **Domain grilling** (optional) — the AI _grills_ you on the domain and the new-implementation vocabulary, cross-references the codebase (and any `LANDSCAPE.md`), and captures a shared glossary.
- 📋 **One lossless spec per story** — `/t2p-SPEC` merges the original story with every refinement decision into one `SPEC.md` that an agent can build from: behaviour, binding architecture decisions, the logic to add, contracts, delivery slices and an AC map. Nothing decided is re-asked or dropped — a source ledger, a precedence rule and an independent coverage audit make sure of it, and a source trace proves it. Only the architecture questions refinement left open are decided with you, one decision brief at a time.
- 🔨 **Test-first, step-by-step implementation** — one delivery slice at a time, small verified steps driven by the AC map, a test per AC, your approval and a commit after each step.
- 🔍 **Built-in review** — the AI reviews its own work against the spec and your project's code quality criteria before you create the PR.
- 🧹 **Context isolation** — each stage runs in a fresh chat session. No context window bloat, no confused models.

> **Current integrations:** Jira (issue tracking) and Azure DevOps (pull requests). Support for additional platforms (GitHub, GitLab, Linear, etc.) is planned. The workflow logic itself is stack-agnostic — configure it for your tech stack, project conventions, and review criteria.

## 🔌 Prerequisites — MCP Servers

This workflow uses [MCP (Model Context Protocol)](https://modelcontextprotocol.io/) servers to interact with external services. Install and configure the servers you need, then enable them in `t2p-config.yaml`.

| Config key     | Purpose       | Stage(s)                                                                             | Example server                                                    |
| -------------- | ------------- | ------------------------------------------------------------------------------------ | ----------------------------------------------------------------- |
| `jira`         | Fetch tickets | `/t2p-JIRA` (auto-run by `/t2p-BUSINESS-REFINE`, `/t2p-TECHNICAL-REFINE`, `/t2p-EXPLORE`, `/t2p-GRILL`, `/t2p-SPEC`); fallback in `/t2p-REVIEW`, `/t2p-CREATE-PR` | [mcp-atlassian](https://github.com/sooperset/mcp-atlassian)       |
| `azure_devops` | Create PRs    | `/t2p-CREATE-PR`                                                                     | [azure-devops-mcp](https://github.com/microsoft/azure-devops-mcp) |

**Without MCP servers:** The workflow still works — the stages that need the ticket will ask you to paste the ticket details once (stored as `ISSUE.md`; `/t2p-EXPLORE` can also run standalone on an area/entry point with no ticket), and `/t2p-CREATE-PR` will generate the PR description for you to create manually. The stages from `/t2p-SPEC` on don't require any MCP servers once `ISSUE.md` exists.

## 🚀 Quick Start

1. Run the install script from the repo root. It copies every stage folder plus the shared `t2p/` folder into your skills directory (default `~/.agents/skills`):

   ```bash
   # macOS / Linux
   ./install.sh

   # Windows (PowerShell)
   .\install.ps1
   ```

   Use `--dir` / `-Dir` to target the skills folder your agent reads (e.g. `~/.claude/skills` for Claude Code, or `<repo>/.agents/skills` for a single workspace):

   ```bash
   ./install.sh --dir ~/.claude/skills
   .\install.ps1 -Dir C:\path\to\project\.agents\skills
   ```

   Re-running the installer updates the skills but keeps your existing `t2p-config.yaml` (use `--force` / `-Force` to overwrite).

2. Edit `<skills-dir>/t2p/t2p-config.yaml`:
   - Enable your MCP servers (Jira, Azure DevOps)
   - Set your spec directory path
   - Map your tech stacks to review criteria and optional persona files
   - Optionally set `explore.persona_agent` for `/t2p-EXPLORE`

3. Install the exploration persona agent (referenced by `/t2p-EXPLORE`, shipped separately from the workflow):

   ```bash
   # macOS / Linux
   ./install-agents.sh

   # Windows (PowerShell)
   .\install-agents.ps1
   ```

4. Run `/t2p-spec PROJ-123` in your agent chat for a refined story. Earlier in the story's life, run `/t2p-business-refine PROJ-123` for the business-level refinement, `/t2p-technical-refine PROJ-123` to prepare the technical refinement, `/t2p-explore PROJ-123` to walk the current implementation, or `/t2p-grill PROJ-123` to grill the domain.

## ⚙️ How It Works

| Stage            | Command          | What it does                                                                                  |
| ---------------- | ---------------- | --------------------------------------------------------------------------------------------- |
| 🎫 **Fetch**     | `/t2p-JIRA`      | Optional/auto: fetch ticket + parent/subtasks/links, persist local ISSUE.md                   |
| 🧑‍💼 **Business** | `/t2p-BUSINESS-REFINE`   | Optional: business refinement agenda (≤15 business questions, today-in-the-system facts, dependencies), BUSINESS-REFINEMENT.md |
| 🔍 **Technical**  | `/t2p-TECHNICAL-REFINE`  | Optional: technical pre-refinement above the code, produces TECHNICAL-REFINEMENT.md                     |
| 🗺️ **Explore**   | `/t2p-EXPLORE`   | Optional: interactive hop-by-hop walkthrough of the current code, optional LANDSCAPE.md       |
| 🧠 **Grill**     | `/t2p-GRILL`     | Optional: domain grilling + new-impl vocabulary, codebase cross-referencing, CONTEXT.md       |
| 📋 **Specify**   | `/t2p-SPEC`      | Merge story + all decisions into one traceable SPEC.md; decide open architecture questions   |
| 🔨 **Implement** | `/t2p-IMPLEMENT` | Implement one delivery slice test-first, step by step, commit after each approved step        |
| 🧪 **Test**      | `/t2p-TEST`      | Optional: close gaps in the spec's AC map                                                     |
| 🔍 **Review**    | `/t2p-REVIEW`    | Review implementation against spec + code quality criteria                                    |
| 🚀 **Ship**      | `/t2p-CREATE-PR` | Create PR with generated description from diff + spec + ticket                                |

See [t2p-workflow.instructions.md](t2p/t2p-workflow.instructions.md) for full pipeline documentation and [t2p-config.yaml](t2p/t2p-config.yaml) for configuration.

## 🎛️ Customization Layers

The workflow separates generic logic from project-specific configuration:

| Layer                     | What                                                         | Where                                                  |
| ------------------------- | ------------------------------------------------------------ | ------------------------------------------------------ |
| **Generic (this repo)**   | Workflow logic, review criteria categories, stage structure  | `t2p-*/SKILL.md`, `t2p/t2p-workflow.instructions.md`   |
| **Domain (your project)** | MCP servers, tech stack, spec directory, project conventions | `t2p/t2p-config.yaml`, workspace `copilot-instructions.md` / `AGENTS.md` |

You never need to fork or edit the generic files — configure the domain layer instead.

## 📂 Files

```
t2p-<stage>/SKILL.md                                   10 workflow stages (jira, business-refine, technical-refine, explore, grill, spec, implement, test, review, create-pr)
t2p-spec/t2p-spec-template.md                          SPEC.md template used by /t2p-SPEC
t2p-business-refine/business-refinement-template.md    BUSINESS-REFINEMENT.md template used by /t2p-BUSINESS-REFINE
t2p-business-refine/evals/                             Test scenarios for /t2p-BUSINESS-REFINE (run them by hand after changing the skill)
t2p-technical-refine/technical-refinement-template.md  TECHNICAL-REFINEMENT.md template used by /t2p-TECHNICAL-REFINE
t2p-technical-refine/technical-refinement-persona.md   Analyst persona (mindset, lenses, boundaries) adopted by /t2p-TECHNICAL-REFINE
t2p-technical-refine/evals/                            Test scenarios for /t2p-TECHNICAL-REFINE (run them by hand after changing the skill)
t2p/t2p-config.yaml                                    User-customizable settings (shared by all stages)
t2p/t2p-workflow.instructions.md                       Pipeline documentation, loaded by every stage
```

> `t2p/` is a support folder, not a skill — it has no `SKILL.md`. Stages reference it relatively (`../t2p/...`), so all folders must be installed side by side in the same skills directory.

> The persona agent adopted by `/t2p-EXPLORE` (`explore.persona_agent`) is **not** in this folder — it lives in the repo's [`agents/`](../../agents/) folder and installs separately via `install-agents.*`. `/t2p-TECHNICAL-REFINE`'s persona ships inside its skill folder.

## 🏗️ Design Principles

- **Skills, not plugins.** Every stage is a plain `SKILL.md` (open Agent Skills standard). No build step, no runtime, no lock-in to one IDE.
- **Configure, don't fork.** Workflow logic lives in skill files. Your project settings live in a YAML config. Update the workflow without losing your config.
- **Works without MCP servers.** Jira and Azure DevOps integrations are optional — the workflow falls back to manual input. The core stages need nothing but your coding agent.

## 🧩 Extending

- **Review criteria:** Create `<stack>-review-criteria.instructions.md` and reference it in `t2p-config.yaml` → `tech_stack` → `review_criteria`. The `/t2p-REVIEW` prompt will load it automatically.
- **Stack persona:** Create an `.agent.md` file defining a domain expert role and reference it in `t2p-config.yaml` → `tech_stack` → `persona`. The `/t2p-SPEC` and `/t2p-IMPLEMENT` prompts will adopt that persona.
- **Refinement persona:** Edit `t2p-technical-refine/technical-refinement-persona.md` to change how `/t2p-TECHNICAL-REFINE` thinks (mindset, analysis lenses, boundaries).
- **Exploration persona:** Add an `.agent.md` to the repo's [`agents/`](../../agents/) folder, install it with `install-agents.*`, and point `t2p-config.yaml` → `explore.persona_agent` at its name. The `/t2p-EXPLORE` prompt will adopt it.
