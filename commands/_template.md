---
# --- Claude Code slash-command fields ---
description: One line shown in the command list — what /this-command does.
argument-hint: "[what to type after the command]"   # optional, e.g. "[pr-number]"
allowed-tools: Bash(git log:*), Read                 # optional — restricts tools for this command

# --- Salon metadata ---
author: your-github-handle
created: 2026-07-01
updated: 2026-07-01
tags: [example, replace-me]
tools: [claude-code]
maturity: draft
---

<!--
The body IS the prompt. Write it as an instruction to the model.
Use $ARGUMENTS for everything the user typed, or $1 $2 for positional args.
-->

Do the thing with $ARGUMENTS.

## Steps
1. …
2. …

## Output
Describe what the user should get back.
