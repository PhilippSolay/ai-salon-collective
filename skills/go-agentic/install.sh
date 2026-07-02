#!/usr/bin/env bash
# Agentic Kit installer — copies the go-agentic skill + command into ~/.claude/.
# Usage: ./install.sh [--force] [--operator "Your Name"]

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="${CLAUDE_HOME:-$HOME/.claude}"
SKILL_SRC="$SCRIPT_DIR/skill"
CMD_SRC="$SCRIPT_DIR/command/go-agentic.md"
SKILL_DST="$CLAUDE_DIR/skills/go-agentic"
CMD_DST="$CLAUDE_DIR/commands/go-agentic.md"

FORCE=0
OPERATOR=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --force) FORCE=1; shift ;;
    --operator) OPERATOR="${2:-}"; shift 2 ;;
    *) echo "Unknown arg: $1" >&2; exit 2 ;;
  esac
done

# --- Sanity checks -----------------------------------------------------------
[[ -d "$SKILL_SRC" ]] || { echo "ERROR: $SKILL_SRC not found. Run from the kit root." >&2; exit 1; }
[[ -f "$CMD_SRC" ]]   || { echo "ERROR: $CMD_SRC not found. Run from the kit root." >&2; exit 1; }

if [[ -d "$SKILL_DST" && $FORCE -eq 0 ]]; then
  echo "ERROR: $SKILL_DST already exists. Re-run with --force to overwrite." >&2
  exit 1
fi

# --- Resolve operator name ---------------------------------------------------
if [[ -z "$OPERATOR" ]]; then
  GIT_NAME="$(git config --global user.name 2>/dev/null || true)"
  DEFAULT_NAME="${GIT_NAME:-the operator}"
  if [[ -t 0 ]]; then
    read -r -p "Your name (for the playbook) [$DEFAULT_NAME]: " OPERATOR || true
  fi
  OPERATOR="${OPERATOR:-$DEFAULT_NAME}"
fi

# --- Install -----------------------------------------------------------------
mkdir -p "$CLAUDE_DIR/skills" "$CLAUDE_DIR/commands"
rm -rf "$SKILL_DST"
cp -R "$SKILL_SRC" "$SKILL_DST"
cp "$CMD_SRC" "$CMD_DST"

# Personalize the playbook placeholder.
PLAYBOOK="$SKILL_DST/templates/AGENTIC_PLAYBOOK.md"
if [[ -f "$PLAYBOOK" ]]; then
  perl -pi -e "s/\Q{{OPERATOR}}\E/$OPERATOR/g" "$PLAYBOOK"
fi

# Make scripts executable.
chmod +x "$SKILL_DST/templates/post-edit-format.sh" 2>/dev/null || true
chmod +x "$SKILL_DST/templates/gate-template.sh" 2>/dev/null || true

# --- Report ------------------------------------------------------------------
echo ""
echo "Installed:"
echo "  skill   -> $SKILL_DST"
echo "  command -> $CMD_DST"
echo "  operator-> $OPERATOR"
echo ""
echo "Next: start a new Claude Code session, cd into a repo, and run /go-agentic"
