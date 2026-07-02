---
# --- Required by Claude Code (the loader reads these two) ---
name: template-skill                      # MUST match the folder name (kebab-case)
description: >-
  One or two sentences describing WHAT this skill does and WHEN to use it.
  Be specific — this is the only text the model sees when deciding to load it.
  e.g. "Fills PDF forms from a JSON of field values. Use when the user wants to
  populate a fillable PDF or asks to auto-complete a form."

# --- Salon metadata (ignored by the loader, keeps our library organized) ---
author: your-github-handle
created: 2026-07-01
updated: 2026-07-01
tags: [example, replace-me]
tools: [claude-code]
maturity: draft
---

# Template Skill

> Delete this template's prose and write your own. Keep it tight — the model
> reads this body once the skill is triggered.

## When to use this

Describe the trigger conditions plainly. When should Claude reach for this — and
when should it NOT?

## Instructions

Step-by-step guidance for the model. Reference bundled files with relative paths:

- Run `scripts/do-thing.py` to …
- See `references/spec.md` for the field format.

## Example

**Input:** …
**Result:** …

## Files in this skill (optional)

```
template-skill/
├── SKILL.md
├── scripts/        # runnable helpers the skill calls
├── references/     # docs the model can read when needed
└── assets/         # templates, images, sample files
```
