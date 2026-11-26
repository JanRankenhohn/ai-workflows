# 🤖 ai-workflows

**Structured AI development workflows as portable Agent Skills.**

Drop-in skills (`SKILL.md`) that guide your coding agent through multi-stage development — invokable, reliable workflows that are customizable to your domain and tech stack. `SKILL.md` is an open standard, so the same files work in VS Code / GitHub Copilot, Claude Code, Cursor, Codex and other skill-aware agents. No extensions, no dependencies, just skills.

## 🧩 The Problem

AI coding agents are powerful but undirected. Without structure, you get inconsistent results, forgotten edge cases, and PRs that need heavy rework. You end up spending more time steering the AI than writing code yourself.

These workflows fix that by giving the AI a **repeatable engineering process** — with developer review at every step. They automate what AI is best at (scanning codebases, generating boilerplate, catching inconsistencies) while keeping the human in control of every decision that matters.

## 📦 Workflows

Each workflow is a self-contained set of skills (one `SKILL.md` folder per stage) plus a shared support folder holding the pipeline instructions (`.instructions.md`) and a config YAML — customizable to your domain, tech stack, and tooling.

| Workflow                                       | Stages | Description                                                                                                                                   |
| ---------------------------------------------- | ------ | --------------------------------------------------------------------------------------------------------------------------------------------- |
| 🎫 **[ticket-to-pr](workflows/ticket-to-pr/)** | 10     | From Jira ticket to a clean PR — prepare refinement, refine, specify, implement, test, review, and ship. One command per stage, full developer control between stages. |

## 🚀 Quick Start

```bash
git clone https://github.com/<your-org>/ai-workflows.git
cd ai-workflows

# Install all workflow stages + standalone skills into ~/.agents/skills
./install.sh        # macOS / Linux
.\install.ps1       # Windows

# Or pick the skills folder your agent reads, e.g. Claude Code or a single workspace
./install.sh --dir ~/.claude/skills
.\install.ps1 -Dir C:\path\to\repo\.agents\skills

# Install standalone agent personas (.agent.md) referenced by workflows, e.g. /t2p-EXPLORE
./install-agents.sh     # macOS / Linux
.\install-agents.ps1    # Windows
```

> The installer copies the skill folders as-is — no per-tool transformation. Re-running it updates the skills but keeps your existing `*-config.yaml` (use `--force` / `-Force` to overwrite).
>
> **Upgrading from the prompt-based version?** Delete the old `t2p-*.prompt.md`, `t2p-workflow.instructions.md`, `t2p-spec-template.md` and `t2p-config.yaml` from your VS Code prompts folder (or `~/.claude/commands/t2p-*.md`) so the stages aren't listed twice. Copy your old config values into `<skills-dir>/t2p/t2p-config.yaml`.

Configure the workflow of your choice, e.g. in `t2p-config.yaml` - See the workflows ReadMe for full setup docs.

## ❓ And what about Skills, instructions etc.?

Everyone loves Skills. But each AI artifact serves a different purpose:

| Artifact                              | What it does                                                                                            | Scope                   |
| ------------------------------------- | ------------------------------------------------------------------------------------------------------- | ----------------------- |
| **Instructions** (`.instructions.md`) | Persistent rules loaded into every chat — coding conventions, naming patterns, architecture constraints | Always-on context       |
| **Skills** (`SKILL.md`)               | Single-action capabilities — "run tests", "format code", "search logs"                                  | One-shot tasks          |
| **Agents** (`.agent.md`)              | Specialized personas with restricted tools — "C# expert", "security reviewer"                           | Role + tool scoping     |
| **Prompts** (`.prompt.md`)            | Reusable user-facing commands — `/fix-bug`, `/add-endpoint`                                             | Single-step actions     |
| **Workflows** (this repo)             | Multi-stage orchestration — chains of user-invoked skills with artifacts, Q&A, and review gates between stages | Multi-session processes |

**Workflows don't replace other artifacts — they compose them.** A workflow stage can load an agent persona, reference your project's instructions, and invoke other skills as part of its steps. The workflow adds what the other artifacts can't provide on their own:

> **Agents are installed separately.** Reusable personas live in [`agents/`](agents/) and install to your VS Code prompts folder via `install-agents.sh` / `install-agents.ps1`. Workflows reference them **by name** through config (e.g. ticket-to-pr's `explore.persona_agent`), so you can swap in your own persona without touching the workflow.

- 🔗 **Stage sequencing** — output from one stage becomes input for the next (refinement → spec → code → tests → review → PR)
- 📄 **Persistent artifacts** — refinement notes and specs are saved to disk so context survives across chat sessions
- ✋ **Review gates** — the developer reviews and approves between every stage
- ⚙️ **Configuration** — one YAML file adapts the entire pipeline to your stack, MCP servers, and conventions

Use instructions for your project rules, skills for your toolbox, agents for expert roles — and workflows to tie them all together into a repeatable development process.

### Already using skills? They work automatically.

Workflow stages define **skill checkpoints** — moments where the workflow pauses to check if you have a relevant skill available. If you do, the workflow uses your skill instead of its default behavior. No configuration needed — skills are matched by their description, not by name.

| Without workflows                                           | With workflows                                                   |
| ----------------------------------------------------------- | ---------------------------------------------------------------- |
| You manually remember to invoke `verify` after coding       | `/t2p-IMPLEMENT` invokes your `verify` skill after every step    |
| You run `commit` before pushing                             | `/t2p-CREATE-PR` picks up your `commit` skill automatically      |
| You have a `pr-title-convention` skill but invoke it ad hoc | `/t2p-CREATE-PR` discovers and applies it when generating the PR |

**Your existing skills become more valuable** when orchestrated by a workflow. You don't change anything — install the workflow, and your skills are used at the right moments.

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines on adding or improving workflows.

## 📄 License

MIT
