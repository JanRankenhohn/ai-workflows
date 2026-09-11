#!/usr/bin/env bash
# Install standalone skills into your user Copilot skills folder.
# Usage: ./install-skills.sh [--dir <path>] [--only <skill-name>]
#
#   --dir <path>      Install into <path> instead of the default user skills folder
#   --only <name>     Install only the named skill (e.g. domain-sketch)
#
# By default, copies every skills/<name>/ folder into ~/.copilot/skills/<name>/.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SOURCE="$SCRIPT_DIR/skills"

if [ ! -d "$SOURCE" ]; then
  echo "Error: $SOURCE not found. Run this script from the repo root." >&2
  exit 1
fi

TARGET=""
ONLY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dir)
      if [ -z "${2:-}" ]; then echo "Error: --dir requires a path." >&2; exit 1; fi
      TARGET="$2"; shift 2 ;;
    --only)
      if [ -z "${2:-}" ]; then echo "Error: --only requires a skill name." >&2; exit 1; fi
      ONLY="$2"; shift 2 ;;
    *) shift ;;
  esac
done

if [ -z "$TARGET" ]; then
  # ~/.copilot/skills across platforms
  TARGET="$HOME/.copilot/skills"
fi

mkdir -p "$TARGET"

installed=0
for skill_dir in "$SOURCE"/*/; do
  name="$(basename "$skill_dir")"
  if [ -n "$ONLY" ] && [ "$name" != "$ONLY" ]; then continue; fi
  if [ ! -f "$skill_dir/SKILL.md" ]; then
    echo "  Skipped $name (no SKILL.md)"
    continue
  fi
  dest="$TARGET/$name"
  mkdir -p "$dest"
  cp "$skill_dir/SKILL.md" "$dest/SKILL.md"
  echo "  Installed $name → $dest/SKILL.md"
  installed=$((installed + 1))
done

echo ""
echo "Done. Installed $installed skill(s) into $TARGET"
