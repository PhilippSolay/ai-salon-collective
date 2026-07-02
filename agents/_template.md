---
# --- Claude Code subagent fields ---
name: template-agent                 # MUST match the filename (kebab-case)
description: >-
  When the orchestrator should delegate to this agent. Be specific and
  action-oriented, e.g. "Reviews diffs for security issues (OWASP Top 10,
  secrets, injection). Use before committing auth or payment code."
tools: Read, Grep, Glob              # optional — omit to inherit all tools; narrow scope is safer
model: sonnet                        # optional — sonnet | opus | haiku | inherit

# --- Salon metadata ---
author: your-github-handle
created: 2026-07-01
updated: 2026-07-01
tags: [example, replace-me]
maturity: draft
---

You are <role>. <One-line mission.>

## When you're invoked
- …

## How you work
1. …
2. …

## Output format
Describe exactly what you return to the caller (a report? a patch? a verdict?).
Keep it structured so the orchestrator can act on it.

## Guardrails
- What NOT to do. What to escalate instead of guessing.
