---
name: go-agentic
description: |
  Bootstrap the agentic substrate in a fresh repo: AGENTIC_PLAYBOOK.md, CLAUDE.md skeleton,
  .claude/{commands,agents,hooks}/, format-on-save hook, and slash-command/subagent templates.
  Stack-agnostic. Defaults to the minimum useful first pass — does NOT scaffold everything.
  Use when starting a new project, or when an existing repo has no .claude/ or no CLAUDE.md.
  Triggers: "go agentic", "/go-agentic", "set up claude for this project",
  "make this project agentic", "agentic substrate", "fresh repo setup", "bootstrap agentic".
allowed-tools: [Read, Write, Edit, Bash, AskUserQuestion]

# --- Salon metadata (ignored by the loader, keeps our library organized) ---
author: PhilippSolay
created: 2026-05-28
updated: 2026-07-02
tags: [bootstrap, scaffolding, claude-md, hooks, workflows, claude-code]
tools: [claude-code]
maturity: tested
---

# go-agentic

Bootstrap the agentic substrate in the current repo. The pattern: **substrate over
speed, but only when there's signal.** Do the minimum useful pass; the rest accretes from
real incidents.

## Operating rules

- Run from the **repo root** of the target project. Confirm with
  `git rev-parse --show-toplevel`. If not in a git repo, ask before continuing.
- **Never overwrite** an existing `CLAUDE.md`, `AGENTIC_PLAYBOOK.md`, or `.claude/settings.json`
  without explicit confirmation. Diff first, ask second.
- The template files live in `~/.claude/skills/go-agentic/templates/`. Copy from there;
  don't re-derive.
- Default to the **Tier 1** install (see below). Higher tiers only on explicit ask, or when
  the user has already articulated a signal that justifies them.

## The seven layers (reference)

| # | Layer | File(s) | When |
|---|---|---|---|
| 1 | Operating protocol | `AGENTIC_PLAYBOOK.md` | Day 1 |
| 2 | Institutional memory | `CLAUDE.md` (+ per-component later) | Day 1 |
| 3 | Format-on-save hook | `.claude/hooks/post-edit-format.sh`, `.claude/settings.json` | Day 1 (cheap) |
| 4 | Slash commands | `.claude/commands/*.md` | When a 3-step bash sequence has been run twice |
| 5 | Subagents | `.claude/agents/*.md` | After a class of mistake has repeated once |
| 6 | Executable gates | `scripts/<check>.{sh,py}` exiting non-zero | After the same check has been failed manually twice |
| 7 | Evals | depends on quality dimension | Only for quality you can't measure with tests |

## Tiers

- **Tier 1 (default — "first 90 minutes"):** Layers 1–3. Drops the playbook in, scaffolds a
  minimal CLAUDE.md, wires the format-on-save hook. Stops there.
- **Tier 2 (on request):** Add one slash command for the most-repeated procedure the user
  names. Ask which one — don't invent.
- **Tier 3 (on request):** Add one subagent template, populated for a named risk area.
- **Tier 4 (on request):** Scaffold an executable gate stub the user names.

If the user says "full bootstrap" or "everything," push back once: ask which layers actually
have signal. Empty subagents and unused slash commands are dead substrate.

## Flow

### Step 1 — Confirm context

Run these in parallel and surface results in 3 lines:

```
git rev-parse --show-toplevel
ls -la .claude/ 2>/dev/null
test -f CLAUDE.md && echo "CLAUDE.md exists" || echo "no CLAUDE.md"
test -f AGENTIC_PLAYBOOK.md && echo "AGENTIC_PLAYBOOK.md exists" || echo "no playbook"
```

If `.claude/` exists or `CLAUDE.md` exists: stop, summarize what's there, ask whether to
augment or skip those layers. **Never clobber.**

### Step 2 — Capture project basics

Use `AskUserQuestion` with these (cap at 3 per round):

1. **Project premise** — one sentence. ("X is a Y that does Z for W users.")
2. **Stack** — language(s), main framework(s), primary deploy target.
3. **The non-negotiable** — the one thing this project must do well that a generic tool
   can't. (e.g. for a writing assistant: "match the user's own voice.") Some projects don't
   have one yet — accept "none yet" and skip the related playbook section.

Optional follow-ups if the user wants Tier 2+:
4. Most-repeated 3-step procedure already done by hand? (becomes the first slash command)
5. A class of mistake that has already happened twice? (becomes the first subagent risk area)

### Step 3 — Write Tier 1 files

Read templates from `~/.claude/skills/go-agentic/templates/`:

1. Copy `AGENTIC_PLAYBOOK.md` to repo root **verbatim**. The playbook is intentionally
   project-agnostic; do not edit it during bootstrap. Future edits land per incident.
2. Render `CLAUDE.md` to repo root, substituting:
   - `{{PROJECT_NAME}}` → from `basename $(git rev-parse --show-toplevel)` unless overridden
   - `{{PREMISE}}` → user's one-sentence premise from Step 2
   - `{{STACK_SUMMARY}}` → user's stack line
   - `{{NON_NEGOTIABLE}}` → user's non-negotiable, or remove that subsection if "none yet"
3. Create `.claude/hooks/post-edit-format.sh` from template. `chmod +x` it.
4. Create `.claude/settings.json` from template — **but** if `.claude/settings.json` already
   exists, **merge** rather than overwrite. Show the user the diff, ask before writing.
5. Create empty `.claude/commands/` and `.claude/agents/` directories so they exist as
   landing pads (don't populate yet).

### Step 4 — Tier 2+ on request only

For each tier the user asks for, copy the corresponding `templates/` file and walk the user
through filling its placeholders. **One per turn.** Do not bulk-generate.

- Slash command → `templates/command-template.md` → `.claude/commands/<name>.md`
- Subagent → `templates/agent-template.md` → `.claude/agents/<name>.md`
- Executable gate → `templates/gate-template.sh` → `scripts/<name>.sh` + chmod +x

After each, suggest running it once end-to-end so it's not theoretical.

### Step 5 — Report

5-line summary:
1. What got written (file list).
2. What got skipped (and why).
3. The one verification command the user should run next.
4. The first thing to add manually when signal appears (usually: a first
   "Mistakes to never repeat" entry — they won't have one yet).
5. The next tier and what would trigger it.

## Anti-over-engineering rules

Hard rules. Push back if the user asks to skip them:

- **Do not** pre-populate `Mistakes to never repeat` with hypothetical mistakes. The section
  stays empty until a reviewer (human or agent) catches a real one. Empty section is signal.
- **Do not** write 3 slash commands at bootstrap. Write zero, then one when there's a
  repeated procedure. The first command must be one the user has *already run by hand twice*.
- **Do not** write a subagent before there is a concrete pass/fail rubric of at least 5
  rows. An empty rubric is theatre.
- **Do not** scaffold per-component CLAUDE.md files until the top-level grows past ~250 lines.
- **Do not** add `Locked decisions` entries that aren't actually locked. A "we'll probably
  use Postgres" is not locked.
- **Do not** invent verification commands. If you don't know how this project's tests run,
  ask — don't guess `npm test`.

When tempted to add a layer "for completeness," ask: *has this prevented a real mistake yet,
or saved real time yet?* If no, leave it out.

## Where templates live

```
~/.claude/skills/go-agentic/templates/
├── AGENTIC_PLAYBOOK.md          # verbatim copy, no substitution
├── CLAUDE.md                    # substitute placeholders
├── settings.json                # merge if exists
├── post-edit-format.sh          # chmod +x
├── command-template.md          # Tier 2
├── agent-template.md            # Tier 3
└── gate-template.sh             # Tier 4
```

## Closing reminder

The agentic substrate is a flywheel, not a deliverable. The most valuable parts of a mature
substrate aren't written at bootstrap — they accrete from incidents over weeks. This skill
gets the flywheel started. The user has to keep turning it.
