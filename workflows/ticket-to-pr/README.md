# 🎫 ticket-to-pr

A structured AI development workflow, shipped as portable **Agent Skills** (VS Code / GitHub Copilot, Claude Code, Cursor, ...), that takes you from a Jira ticket to a pull request — with planning, specification, implementation, testing, and review stages.

```
[/t2p-JIRA] → [/t2p-REFINE] → [/t2p-EXPLORE] → [/t2p-GRILL] → /t2p-PLAN → /t2p-SPEC → /t2p-IMPLEMENT → /t2p-TEST → /t2p-REVIEW → /t2p-CREATE-PR
```

Each stage runs in its own chat session with developer review between stages. Stage names are written in caps throughout the docs; the actual skill command is lowercase (e.g. `/t2p-plan`).

- 🎫 **Fetch once, reuse everywhere** — `/t2p-JIRA` pulls the ticket plus its parent/epic, subtasks, and linked issues into a local `ISSUE.md` snapshot. `/t2p-REFINE`, `/t2p-EXPLORE`, `/t2p-GRILL`, and `/t2p-PLAN` read that snapshot instead of re-hitting Jira on every run — and create it automatically the first time it's needed.

- 🔍 **Pre-refinement first** (optional) — before the story is even ready, the AI analyzes it above the code level (quality, ambiguity, edge cases, architecture, ecosystem impact) and produces a meeting-ready `REFINEMENT.md`. No live Q&A — it hands you a discussion agenda. Uses a swappable agent persona (`refinement.persona_agent`).
- 🗺️ **Code exploration** (optional) — an interactive, hop-by-hop walkthrough of how the relevant code works **today**, following the real data flow from entry point deeper into the system, so you build a deep mental model of the status quo. The AI _teaches_ you the code. Chat-first with clickable file links and focused excerpts; an optional condensed `LANDSCAPE.md` at the end. Uses a swappable agent persona (`explore.persona_agent`).
- 🧠 **Domain grilling** (optional) — the AI _grills_ you on the domain and the new-implementation vocabulary, cross-references the codebase (and any `LANDSCAPE.md`), and captures a shared glossary before planning.
- 🎯 **Ticket challenge before planning** — the AI challenges your ticket in detail and gains common understanding together with you about the domain and problem to solve.
- 📋 **Design walkthrough before code** — the AI designs the change _with_ you hop-by-hop in chat, then captures the agreed design as a **thin decision-spec** (approach + why, contracts, behaviors, edge cases) — not an abstract file dump. Behavioral subtasks get Given/When/Then behaviors that double as the test plan.
- 🔨 **Step-by-step implementation** — changes are made one logical step at a time with a build check and your approval after each.
- 🔍 **Built-in review** — the AI reviews its own work against the spec and your project's code quality criteria before you create the PR.
- 🧹 **Context isolation** — each stage runs in a fresh chat session. No context window bloat, no confused models.

> **Current integrations:** Jira (issue tracking) and Azure DevOps (pull requests). Support for additional platforms (GitHub, GitLab, Linear, etc.) is planned. The workflow logic itself is stack-agnostic — configure it for your tech stack, project conventions, and review criteria.

## 🔌 Prerequisites — MCP Servers

This workflow uses [MCP (Model Context Protocol)](https://modelcontextprotocol.io/) servers to interact with external services. Install and configure the servers you need, then enable them in `t2p-config.yaml`.

| Config key     | Purpose       | Stage(s)                                                                             | Example server                                                    |
| -------------- | ------------- | ------------------------------------------------------------------------------------ | ----------------------------------------------------------------- |
| `jira`         | Fetch tickets | `/t2p-JIRA`, `/t2p-REFINE`, `/t2p-EXPLORE`, `/t2p-GRILL`, `/t2p-PLAN`, `/t2p-REVIEW` | [mcp-atlassian](https://github.com/sooperset/mcp-atlassian)       |
| `azure_devops` | Create PRs    | `/t2p-CREATE-PR`                                                                     | [azure-devops-mcp](https://github.com/microsoft/azure-devops-mcp) |

**Without MCP servers:** The workflow still works — `/t2p-EXPLORE`, `/t2p-GRILL`, and `/t2p-PLAN` will ask you to paste the ticket details (or `/t2p-EXPLORE` can run standalone on an area/entry point with no ticket), and `/t2p-CREATE-PR` will generate the PR description for you to create manually. The middle stages (`/t2p-SPEC`, `/t2p-IMPLEMENT`, `/t2p-TEST`, `/t2p-REVIEW`) don't require any MCP servers.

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
   - Optionally set `refinement.persona_agent` for `/t2p-REFINE`

3. Install the refinement persona agent (referenced by `/t2p-REFINE`, shipped separately from the workflow):

   ```bash
   # macOS / Linux
   ./install-agents.sh

   # Windows (PowerShell)
   .\install-agents.ps1
   ```

4. Run `/t2p-plan PROJ-123` in your agent chat (or `/t2p-refine PROJ-123` to prep a story for a refinement meeting, `/t2p-explore PROJ-123` to walk the current implementation, or `/t2p-grill PROJ-123` to grill the domain).

## ⚙️ How It Works

| Stage            | Command          | What it does                                                                                  |
| ---------------- | ---------------- | --------------------------------------------------------------------------------------------- |
| 🎫 **Fetch**     | `/t2p-JIRA`      | Optional/auto: fetch ticket + parent/subtasks/links, persist local ISSUE.md                   |
| 🔍 **Refine**    | `/t2p-REFINE`    | Optional: pre-refinement story analysis above the code, produces REFINEMENT.md                |
| 🗺️ **Explore**   | `/t2p-EXPLORE`   | Optional: interactive hop-by-hop walkthrough of the current code, optional LANDSCAPE.md       |
| 🧠 **Grill**     | `/t2p-GRILL`     | Optional: domain grilling + new-impl vocabulary, codebase cross-referencing, CONTEXT.md       |
| 🎯 **Plan**      | `/t2p-PLAN`      | Critical analysis of the ticket, Q&A, group subtasks into PR-sized chunks                     |
| 📋 **Specify**   | `/t2p-SPEC`      | Interactive design walkthrough, capture a thin decision-spec (approach, contracts, behaviors) |
| 🔨 **Implement** | `/t2p-IMPLEMENT` | Implement from the decision spec step-by-step, pause after each step for review               |
| 🧪 **Test**      | `/t2p-TEST`      | Generate tests from the spec's behaviors (each Bn → at least one test)                        |
| 🔍 **Review**    | `/t2p-REVIEW`    | Review implementation against spec + code quality criteria                                    |
| 🚀 **Ship**      | `/t2p-CREATE-PR` | Create PR with generated description from diff + Jira context                                 |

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
t2p-<stage>/SKILL.md                 10 workflow stages (jira, refine, explore, grill, plan, spec, implement, test, review, create-pr)
t2p-spec/t2p-spec-template.md        Template used by /t2p-SPEC
t2p/t2p-config.yaml                  User-customizable settings (shared by all stages)
t2p/t2p-workflow.instructions.md     Pipeline documentation, loaded by every stage
```

> `t2p/` is a support folder, not a skill — it has no `SKILL.md`. Stages reference it relatively (`../t2p/...`), so all folders must be installed side by side in the same skills directory.

> The persona agents adopted by `/t2p-REFINE` (`refinement.persona_agent`) and `/t2p-EXPLORE` (`explore.persona_agent`) are **not** in this folder — they live in the repo's [`agents/`](../../agents/) folder and install separately via `install-agents.*`.

## 🏗️ Design Principles

- **Skills, not plugins.** Every stage is a plain `SKILL.md` (open Agent Skills standard). No build step, no runtime, no lock-in to one IDE.
- **Configure, don't fork.** Workflow logic lives in skill files. Your project settings live in a YAML config. Update the workflow without losing your config.
- **Works without MCP servers.** Jira and Azure DevOps integrations are optional — the workflow falls back to manual input. The core stages need nothing but your coding agent.

## 🧩 Extending

- **Review criteria:** Create `<stack>-review-criteria.instructions.md` and reference it in `t2p-config.yaml` → `tech_stack` → `review_criteria`. The `/t2p-REVIEW` prompt will load it automatically.
- **Stack persona:** Create an `.agent.md` file defining a domain expert role and reference it in `t2p-config.yaml` → `tech_stack` → `persona`. The `/t2p-SPEC` and `/t2p-IMPLEMENT` prompts will adopt that persona.
- **Refinement persona:** Add an `.agent.md` to the repo's [`agents/`](../../agents/) folder, install it with `install-agents.*`, and point `t2p-config.yaml` → `refinement.persona_agent` at its name. The `/t2p-REFINE` prompt will adopt it.
- **Exploration persona:** Add an `.agent.md` to the repo's [`agents/`](../../agents/) folder, install it with `install-agents.*`, and point `t2p-config.yaml` → `explore.persona_agent` at its name. The `/t2p-EXPLORE` prompt will adopt it.
