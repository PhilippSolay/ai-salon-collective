#!/usr/bin/env bash
# {{NAME}} — executable gate.
#
# This is a GATE, not advice. Exit codes are load-bearing:
#   0  → SAFE TO MERGE / PASS
#   1  → BLOCK; downstream gates must halt
#   2  → indeterminate (no inputs found, environment broken); investigate
#
# Save to scripts/{{name}}.sh, chmod +x, then wire it into a slash command at
# .claude/commands/{{name}}.md so it can be invoked uniformly.
#
# Rules:
# - Print a machine-greppable verdict line at the end ("Verdict: ...").
# - Print the exact remediation (SQL / diff / command) on failure — no vague "fix it".
# - Never use --force, --no-verify, or skip flags. A gate that can be skipped is not a gate.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

FAIL=0
INPUTS_FOUND=0

# --- Discover inputs ---------------------------------------------------------
# Example: iterate over migration files, route definitions, fixtures, etc.
# Replace this loop with the actual check.
for FILE in /dev/null; do
  [[ ! -f "$FILE" ]] && continue
  INPUTS_FOUND=$((INPUTS_FOUND + 1))

  # --- Per-input check ------------------------------------------------------
  # if grep -q "PATTERN_THAT_INDICATES_FAILURE" "$FILE"; then
  #   echo "FAIL  $FILE — <reason>"
  #   echo "  Fix: <exact remediation>"
  #   FAIL=$((FAIL + 1))
  # else
  #   echo "PASS  $FILE"
  # fi
  :
done

# --- Report ------------------------------------------------------------------
if [[ $INPUTS_FOUND -eq 0 ]]; then
  echo "Verdict: INDETERMINATE — no inputs found"
  exit 2
fi

if [[ $FAIL -gt 0 ]]; then
  echo "Verdict: BLOCK ($FAIL of $INPUTS_FOUND failed)"
  exit 1
fi

echo "Verdict: SAFE TO MERGE ($INPUTS_FOUND of $INPUTS_FOUND passed)"
exit 0
