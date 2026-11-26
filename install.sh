#!/usr/bin/env bash
# Install all skills from this repo (workflow stages + standalone skills) into an Agent Skills folder.
# SKILL.md is a cross-tool standard, so the same files work in VS Code / Copilot, Claude Code, Cursor, Codex, ...
# Usage: ./install.sh [--dir <path>] [--force]
#
#   --dir <path>   Target skills folder (default: ~/.agents/skills). Examples:
#                    ~/.claude/skills              Claude Code
#                    ~/.copilot/skills             VS Code / Copilot
#                    /path/to/repo/.agents/skills  workspace-level install
#   --force        Also overwrite existing *-config.yaml files (otherwise your settings are kept)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET="$HOME/.agents/skills"
FORCE=false

while [ $# -gt 0 ]; do
  case "$1" in
    --dir)
      if [ -z "${2:-}" ]; then echo "Error: --dir requires a path." >&2; exit 1; fi
      TARGET="$2"; shift 2 ;;
    --force)
      FORCE=true; shift ;;
    *) echo "Error: unknown option $1" >&2; exit 1 ;;
  esac
done

mkdir -p "$TARGET"
installed=0

# Each workflow subfolder (e.g. workflows/ticket-to-pr/t2p-spec) and each skills/<name> folder is installed as-is.
for src in "$SCRIPT_DIR"/workflows/*/*/ "$SCRIPT_DIR"/skills/*/; do
  [ -d "$src" ] || continue
  src="${src%/}"
  name="$(basename "$src")"
  dest="$TARGET/$name"

  while IFS= read -r rel; do
    rel="${rel#./}"
    if [[ "$rel" == *-config.yaml ]] && [ -f "$dest/$rel" ] && [ "$FORCE" != true ]; then
      echo "  Kept existing $name/$rel (use --force to overwrite)"
      continue
    fi
    mkdir -p "$dest/$(dirname "$rel")"
    cp "$src/$rel" "$dest/$rel"
  done < <(cd "$src" && find . -type f)

  echo "  Installed $name"
  installed=$((installed + 1))
done

echo ""
echo "Installed $installed folder(s) into $TARGET"

# Stages that no longer exist in this repo. Removed so they don't linger in the command picker.
for name in t2p-plan t2p-po-prep t2p-refine; do
  if [ -f "$TARGET/$name/SKILL.md" ]; then
    rm -rf "${TARGET:?}/$name"
    echo "  Removed retired $name"
  fi
done

echo "Configure the ticket-to-pr workflow in $TARGET/t2p/t2p-config.yaml, then run /t2p-technical-refine PROJ-123 or /t2p-spec PROJ-123."
