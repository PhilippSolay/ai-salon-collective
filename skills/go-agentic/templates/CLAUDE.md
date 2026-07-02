# {{PROJECT_NAME}} — Agent Handbook

> **Read [`AGENTIC_PLAYBOOK.md`](AGENTIC_PLAYBOOK.md) before any work in this repo.**
> The playbook is the operating protocol (task gate, verification, communication style,
> hard guardrails). This handbook is the project-specific layer on top of it.

## Premise

{{PREMISE}}

Stack: {{STACK_SUMMARY}}

---

## Non-negotiable

{{NON_NEGOTIABLE}}

<!--
  Remove this whole section if there is no single non-negotiable yet.
  The non-negotiable is the one quality this project must do better than a generic tool.
  Every design decision is measured against it. Add it only when it's real.
-->

---

## Locked decisions (do not revisit without a reason)

<!--
  Add entries here only as decisions actually lock. A "we'll probably use X" is NOT a
  locked decision. Each entry: one line, with the *why* in the same line if it fits.

  Examples to inspire shape (delete after reading):
  - **Auth:** <provider> with <mechanism>. No <alternative> for v1.
  - **Database:** <engine> with <isolation model>.
  - **Deploy target:** <host>. <constraint that follows>.
-->

_(Empty — add entries here when a decision actually locks.)_

---

## Mistakes to never repeat

> Populated as incidents occur. Format: **what went wrong** → root cause → rule.
> Per the playbook §6: when a reviewer catches anything, the rule lands here as the
> **first commit** of the fix — before the code change.

_(Empty — add entries here when something bites us.)_

---

## Critical traps

<!--
  Gotchas already known at project start. Examples:
  - "X command resets CWD between calls — always use absolute paths."
  - "Y framework shadows the stdlib Z type — use the fully-qualified name."

  Add the traps you already know, leave it short otherwise. Bigger than 5 entries means
  the project has a real gotcha problem that should be solved at the framework level.
-->

_(Empty — add traps here as they surface.)_

---

## Per-component guides

<!--
  Once the top-level grows past ~250 lines, split per-component CLAUDE.md files and
  link them here. Don't pre-create empty per-component files.
-->

_(None yet — single-component project.)_

---

## Build / run / test

```bash
# Pre-commit gate (<60s)
# TODO: replace with the actual command for this project
# e.g.: bash scripts/preflight.sh

# Full local test suite
# TODO: replace
```

---

## Stack pins

<!--
  Pin the versions that matter, with the *why*. A version without a reason is just a
  number; a version with a reason is a decision.

  Add entries when a version constraint becomes load-bearing (transitive dep conflict,
  breaking-change vintage, security floor).
-->

| Dependency | Pinned value | Why it matters |
|---|---|---|
| _(none yet)_ | — | — |

---

## Verification matrix

<!--
  Fill in the actual commands as you write them. Until then, the rows describe intent.
-->

| Change touches | Required verification |
|---|---|
| {{PROJECT_NAME}} core code | _(test command — TODO)_ |
| Database / access control | _(audit + cross-tenant isolation test — TODO)_ |
| Prompts / LLM behavior | _(quality eval — TODO if applicable)_ |
| Frontend UI | Design subagent review + screenshot |

---

*This file is institutional memory. It grows from real incidents, not from speculation.*
