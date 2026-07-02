#!/usr/bin/env bash
# PostToolUse hook: auto-format edited files by extension.
# Receives a JSON object on stdin with tool_name and tool_input.
# Exits 0 always — formatting failures are warnings, not blockers.

set -euo pipefail

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | python3 -c "
import json, sys
data = json.load(sys.stdin)
path = data.get('tool_input', {}).get('file_path', '')
print(path)
" 2>/dev/null || true)

[[ -z "$FILE_PATH" ]] && exit 0
[[ ! -f "$FILE_PATH" ]] && exit 0

EXT="${FILE_PATH##*.}"

case "$EXT" in
  swift)
    command -v swiftformat &>/dev/null && swiftformat "$FILE_PATH" --quiet 2>/dev/null || true
    ;;
  py)
    command -v ruff &>/dev/null && ruff format --quiet "$FILE_PATH" 2>/dev/null || true
    ;;
  ts|tsx|js|jsx)
    if command -v prettier &>/dev/null; then
      prettier --write --log-level=error "$FILE_PATH" 2>/dev/null || true
    elif command -v biome &>/dev/null; then
      biome format --write "$FILE_PATH" 2>/dev/null || true
    fi
    ;;
  go)
    command -v gofmt &>/dev/null && gofmt -w "$FILE_PATH" 2>/dev/null || true
    ;;
  rs)
    command -v rustfmt &>/dev/null && rustfmt --quiet "$FILE_PATH" 2>/dev/null || true
    ;;
  sql)
    if command -v sql-formatter &>/dev/null; then
      FORMATTED=$(sql-formatter "$FILE_PATH" 2>/dev/null) || true
      [[ -n "$FORMATTED" ]] && echo "$FORMATTED" > "$FILE_PATH"
    fi
    ;;
  json)
    if command -v jq &>/dev/null; then
      TMP=$(mktemp)
      jq . "$FILE_PATH" > "$TMP" 2>/dev/null && mv "$TMP" "$FILE_PATH" || rm -f "$TMP"
    fi
    ;;
esac

exit 0
