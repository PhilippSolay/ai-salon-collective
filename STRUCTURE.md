# Structure Guide

How this repo is laid out, what goes where, and the conventions that keep it browsable as it grows. When in doubt, **copy the nearest `_template` and match the neighbors.**

---

## Directory map

```
ai-salon-repository/
├── README.md              # front door
├── STRUCTURE.md           # this file
├── CONTRIBUTING.md        # how to add things + review checklist
├── CODE_OF_CONDUCT.md     # community norms
├── LICENSE                # MIT
├── .github/               # PR + issue templates
│
├── skills/                # Agent Skills (SKILL.md folders)
│   ├── README.md          #   index
│   └── _template/         #   copy this
│       └── SKILL.md
│
├── agents/                # subagent definitions (one .md each)
│   ├── README.md
│   └── _template.md
│
├── commands/              # slash commands (one .md each)
│   ├── README.md
│   └── _template.md
│
├── prompts/               # portable prompts, by domain
│   ├── README.md
│   ├── _template.md
│   ├── development/
│   ├── research/
│   ├── prompting/         # prompts about prompting (meta)
│   └── writing/
│
├── mcp/                   # MCP server recipes
│   ├── README.md
│   └── _template.md
│
├── guides/                # playbooks, how-tos, learnings
│   ├── README.md
│   └── _template.md
│
└── research/              # notes, experiments, comparisons
    ├── README.md
    └── _template.md
```

---

## What goes where

Pick the folder by **what the artifact _is_**, not what it's about. A prompt about debugging is a `prompt`, not a `guide`. A reusable Claude Code skill for debugging is a `skill`.

| If it's… | …it goes in | Format |
|---|---|---|
| A capability Claude Code loads on demand (has a `SKILL.md`) | `skills/` | folder + `SKILL.md` |
| A specialized subagent (system prompt + tool scope) | `agents/` | single `.md` with frontmatter |
| A `/slash` command you invoke | `commands/` | single `.md` |
| A copy-pasteable prompt for any assistant | `prompts/<domain>/` | single `.md` |
| An MCP server setup + how to use it | `mcp/` | single `.md` (+ optional config) |
| A how-to, playbook, or lesson learned | `guides/` | single `.md` |
| Paper notes, an experiment, a model comparison | `research/` | single `.md` |

**Not sure between two?** Prefer the more specific / more executable one (`skill` > `command` > `prompt`). Cross-link from the other with a one-line pointer instead of duplicating.

---

## Naming conventions

- **Files & folders:** `kebab-case`, descriptive, no dates in the name. `pdf-form-filler`, not `PDFFormFiller` or `skill1`.
- **Skills:** folder name **is** the skill name and must match the `name:` in `SKILL.md` (lowercase, hyphenated — this is a Claude Code requirement).
- **Agents / commands:** filename is the invocable name. `security-reviewer.md` → agent `security-reviewer`; `changelog.md` → `/changelog`.
- **Prompts / guides / research:** `kebab-case.md`, verb-first when it's an action (`summarize-a-paper.md`, `refactor-to-hooks.md`).
- **No spaces, no `README` collisions** — the only `README.md` per folder is the index.

---

## Metadata block (required on every contribution)

Every file carries a small YAML frontmatter block so the library stays searchable and attributable. Copy it from the template; fill every field.

```yaml
---
title: Short human title
author: your-github-handle
created: 2026-07-01           # ISO date, absolute (no "today")
updated: 2026-07-01           # bump when you change it
tags: [debugging, python]     # lowercase, reuse existing tags where you can
tools: [claude-code]          # claude-code | chatgpt | cursor | gemini | any
maturity: tested              # draft | tested | battle-tested
---
```

**Skills are special.** A `SKILL.md` requires Claude Code's own frontmatter — `name` and `description` are the two that matter to the loader. Add the salon fields (`author`, `tags`, `maturity`, …) alongside them; unknown keys are ignored by the tool but keep us organized. See [`skills/_template/SKILL.md`](skills/_template/SKILL.md).

### Maturity levels

| Level | Meaning |
|---|---|
| `draft` | Works for me once; unpolished; shared early on purpose. |
| `tested` | Used it a few times, does what it says. |
| `battle-tested` | Relied on in real work repeatedly; edge cases handled. |

Nothing wrong with `draft` — shipping rough beats hoarding. Mark it honestly so others calibrate.

---

## Cross-linking

Link related artifacts with a relative markdown link so the graph stays connected:

```markdown
See also: [/changelog command](../commands/changelog.md), [guide: release flow](../guides/release-flow.md)
```

---

## Growth rules (keep it from sprawling)

- **New top-level folder** = its own PR + a line added to this map. Don't add one casually; most things fit an existing bucket.
- **New `prompts/` subdomain** when a domain has ~5+ prompts and a clear theme. Until then, use tags.
- **Assets** (images, sample files) live next to the artifact that needs them, in an `assets/` subfolder. Keep binaries small.
- **One idea per file.** Many small files beat few large ones — easier to find, review, and reuse.
