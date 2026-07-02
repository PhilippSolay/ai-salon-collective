---
description: Bootstrap the agentic substrate in the current repo (AGENTIC_PLAYBOOK.md, CLAUDE.md skeleton, .claude/{commands,agents,hooks}/, format-on-save hook). Stack-agnostic. Defaults to a minimum useful pass — does NOT scaffold everything.
argument-hint: "(optional) a tier or a specific layer to add"
allowed-tools: Read, Write, Edit, Bash, AskUserQuestion

# --- Salon metadata ---
author: PhilippSolay
created: 2026-05-28
updated: 2026-07-02
tags: [bootstrap, scaffolding, claude-md, hooks, workflows]
tools: [claude-code]
maturity: tested
---

> **Slash-command form** of the [`go-agentic` skill](../skills/go-agentic/). The skill is
> what Claude reaches for automatically; this command is the explicit invocation. Both need
> the skill installed (it carries the `templates/`).

Read and follow the go-agentic skill at `~/.claude/skills/go-agentic/SKILL.md` (or
`.claude/skills/go-agentic/SKILL.md` if you installed it project-scoped).

Current directory: $PWD
Arguments: $ARGUMENTS

Default to Tier 1 (playbook + CLAUDE.md skeleton + format-on-save hook). Only proceed to
higher tiers if the user names a specific repeated procedure / mistake / quality dimension.
Never overwrite an existing CLAUDE.md, AGENTIC_PLAYBOOK.md, or .claude/settings.json without
explicit confirmation.
