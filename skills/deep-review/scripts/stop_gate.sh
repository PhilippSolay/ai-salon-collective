#!/usr/bin/env bash
# stop_gate.sh — deterministic Stop-hook gate for the deep-review skill.
#
# Wire as a Claude Code Stop hook. It blocks the turn from ending until the review
# is genuinely green: no unresolved `blocking` findings AND all Phase-1 gates pass.
# Claude Code force-ends after 8 consecutive blocks, so this can't hang a session.
#
# Contract (exit codes, per Claude Code hook spec):
#   exit 0  -> allow stop (review is green)
#   exit 2  -> block stop; stderr is fed back to Claude as the reason to keep working
#   other   -> non-blocking error surfaced to the user (misconfig, missing state)
#
# Reads REVIEW_STATE.json (schema in SKILL.md). Override path with REVIEW_STATE_PATH.
# Depends only on bash + python3 (already required by run_evals.py).
#
# .claude/settings.json:
#   { "hooks": { "Stop": [ { "hooks": [
#       { "type": "command", "command": "bash scripts/stop_gate.sh" } ] } ] } }

set -uo pipefail

STATE="${REVIEW_STATE_PATH:-REVIEW_STATE.json}"

# Respect the loop-breaker: if we're already inside a Stop-hook continuation, don't
# re-block indefinitely on malformed state — let Claude Code's own counter handle it.
HOOK_INPUT="$(cat 2>/dev/null || true)"

if [ ! -f "$STATE" ]; then
  echo "deep-review: no $STATE yet — review hasn't reached a gated phase." >&2
  exit 2
fi

python3 - "$STATE" <<'PY'
import json, sys

state_path = sys.argv[1]
try:
    with open(state_path) as f:
        s = json.load(f)
except Exception as e:
    print(f"deep-review: cannot read {state_path}: {e}", file=sys.stderr)
    sys.exit(3)  # non-blocking error: misconfig, not a review failure

problems = []

# 1. Phase-1 gates must all be pass or explicitly skipped.
gates = s.get("gates", {}) or {}
bad_gates = [k for k, v in gates.items() if v not in ("pass", "skipped")]
if bad_gates:
    problems.append("gates not green: " + ", ".join(f"{k}={gates[k]}" for k in bad_gates))
if not gates:
    problems.append("no gates recorded (Phase 1 hasn't run)")

# 2. No unresolved blocking findings.
open_blocking = [
    f.get("id", "?")
    for f in (s.get("findings", []) or [])
    if f.get("severity") == "blocking" and f.get("status") != "resolved"
]
# Trust an explicit open_blocking list if present.
open_blocking = list(dict.fromkeys(open_blocking + (s.get("open_blocking", []) or [])))
if open_blocking:
    problems.append("unresolved blocking: " + ", ".join(map(str, open_blocking)))

# 3. If a verdict is recorded, it must be SHIP.
verdict = s.get("verdict")
if verdict and verdict.upper() != "SHIP" and not problems:
    problems.append(f"verdict={verdict}")

if problems:
    print("deep-review gate BLOCKED — " + "; ".join(problems) +
          ". Resolve these, update REVIEW_STATE.json, then finish.", file=sys.stderr)
    sys.exit(2)   # block the stop

print("deep-review gate GREEN — clear to ship.", file=sys.stderr)
sys.exit(0)
PY
