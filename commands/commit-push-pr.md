---
description: Commit all current changes, push, and open a pull request — branches off main first if needed.
argument-hint: "(optional) extra context for the commit / PR message"
allowed-tools: Bash(git checkout:*), Bash(git add:*), Bash(git status:*), Bash(git push:*), Bash(git commit:*), Bash(gh pr create:*), Bash(git diff:*), Bash(git branch:*), Bash(git log:*)

# --- Salon metadata ---
author: PhilippSolay
created: 2026-04-26
updated: 2026-07-02
tags: [git, github, pull-request, automation, claude-code]
tools: [claude-code]
maturity: battle-tested
---

# Context
- Current git status: !`git status`
- Current git diff (staged and unstaged changes): !`git diff HEAD`
- Current branch: !`git branch --show-current`

# Your task
Based on the above changes (and this optional extra context: $ARGUMENTS):

1. Create a new branch if on `main` (use a descriptive branch name based on the changes).
2. Stage all changed files with `git add`.
3. Create a single commit with an appropriate conventional-commit message.
4. Push the branch to origin with the `-u` flag.
5. Open a pull request with `gh pr create`, including a summary of the changes.

You have the capability to call multiple tools in a single response. You MUST do all of the
above in a single message. Do not use any other tools or do anything else. Do not send any
other text or messages besides these tool calls.
