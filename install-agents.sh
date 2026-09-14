#!/usr/bin/env bash
# Install standalone agent personas (.agent.md) into VS Code (Copilot).
# Agents are separate from workflows — the ticket-to-pr workflow references them by name
# via `refinement.persona_agent` in t2p-config.yaml, but does not ship them.
#
# Usage: ./install-agents.sh [--workspace <path>] [--only <agent-name>] [--force]
#
#   --workspace <path>   Install into <path>/.github/prompts instead of the user-level folder
#   --only <name>        Install only the named agent (filename without .agent.md)
#   --force              Overwrite an agent file even if it already exists
#
# By default, copies every agents/*.agent.md into the VS Code user prompts folder
# (the same folder VS Code discovers .prompt.md and .agent.md files in).

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$SCRIPT_DIR/agents"

if [ ! -d "$SOURCE" ]; then
  echo "Error: $SOURCE not found. Run this script from the repo root." >&2
  exit 1
fi

WORKSPACE=""
ONLY=""
FORCE=false
while [ $# -gt 0 ]; do
  case "$1" in
    --workspace)
      if [ -z "${2:-}" ]; then echo "Error: --workspace requires a path." >&2; exit 1; fi
      WORKSPACE="$2"; shift 2 ;;
    --only)
      if [ -z "${2:-}" ]; then echo "Error: --only requires an agent name." >&2; exit 1; fi
      ONLY="$2"; shift 2 ;;
    --force)
      FORCE=true; shift ;;
    *) shift ;;
  esac
done

if [ -n "$WORKSPACE" ]; then
  TARGET="$WORKSPACE/.github/prompts"
else
  case "$(uname -s)" in
    Darwin)  TARGET="$HOME/Library/Application Support/Code/User/prompts" ;;
    Linux*)  TARGET="${XDG_CONFIG_HOME:-$HOME/.config}/Code/User/prompts" ;;
    MINGW*|MSYS*|CYGWIN*) TARGET="$APPDATA/Code/User/prompts" ;;
    *) echo "Error: Unsupported OS. Copy agents/*.agent.md manually." >&2; exit 1 ;;
  esac
fi

mkdir -p "$TARGET"

installed=0
skipped=0
for agent_file in "$SOURCE"/*.agent.md; do
  [ -e "$agent_file" ] || continue
  base="$(basename "$agent_file")"
  name="${base%.agent.md}"
  if [ -n "$ONLY" ] && [ "$name" != "$ONLY" ]; then continue; fi

  dest="$TARGET/$base"
  if [ -f "$dest" ] && [ "$FORCE" != true ]; then
    echo "  Skipped $base (already exists - use --force to overwrite)"
    skipped=$((skipped + 1))
    continue
  fi

  cp "$agent_file" "$dest"
  echo "  Installed $base -> $dest"
  installed=$((installed + 1))
done

echo ""
echo "Done. Installed $installed agent(s) into $TARGET"
if [ "$skipped" -gt 0 ]; then
  echo "Skipped $skipped agent file(s) (use --force to overwrite)"
fi
echo ""
echo "Reference an agent from t2p-config.yaml via 'refinement.persona_agent: <name>' or 'explore.persona_agent: <name>'."
