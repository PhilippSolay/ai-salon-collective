---
name: remember-conversation
description: Capture the current Claude conversation as a structured memory note saved to Obsidian, optimized for later recall by an agent. Use this skill whenever the user says "remember this conversation", "save this chat to memory", "/remember", "capture this to Obsidian", "log this conversation", "keep this for later", "save this to my vault", or asks to distill the conversation they just had into a permanent, searchable note. Produces a title, tags, summary, findings, open questions, core links, and a "so what" (implications and next actions), then writes it to the vault via the Obsidian MCP.

# --- Salon metadata (ignored by the loader, keeps our library organized) ---
author: PhilippSolay
created: 2026-06-24
updated: 2026-07-02
tags: [memory, obsidian, notes, recall, knowledge-management, claude-code]
tools: [claude-code]
maturity: tested
requires: Obsidian MCP server (obsidian_create_note / obsidian_create_folder)
---

# Remember Conversation

Turn the conversation you just had into a structured memory note saved to your Obsidian vault — built to be re-found and re-loaded by an agent later, not just read by a human.

## Overview

This skill runs a three-step pipeline:
1. **Review** — scan the entire current conversation in context
2. **Distill** — extract title, tags, summary, findings, questions, links, and "so what"
3. **Save** — write a recall-optimized note to Obsidian via MCP

If the user passed a focus hint (e.g. `/remember the deployment decisions`), weight the distillation toward that, but still capture the rest.

---

## Step 1: Review the Conversation

Read the **full conversation currently in context** — every turn from the start of this session to now. This is the source material; there is no URL or file to fetch.

Do not skim. The whole point is to preserve what would otherwise be lost when the context window closes. Pay special attention to:
- **Decisions made** and the reasoning behind them (not just the conclusion — *why*)
- **Exact technical specifics**: file paths, commands, config values, version numbers, API names, env vars, model names, costs, dimensions, ports, URLs
- **Things that were tried and rejected**, and why — these prevent re-litigating dead ends later
- **Anything the user flagged as important** or returned to more than once

The failure mode to avoid: a vague, abstracted summary that reads fine but loses the one config value or file path the user actually needed to recall. Specifics > prose.

---

## Step 2: Distill

Produce the following. Write everything so it stands on its own — an agent reading this note months from now has zero conversation context, so never write "we decided X" without saying what X is and why.

**TITLE**
A specific, searchable title. Name the actual subject, not the activity. Good: "Postgres connection-pool exhaustion under burst load + pgbouncer fix". Bad: "Conversation about the database".

**TAGS**
4–8 tags. Mix of: domain (e.g. `claude-code`, `obsidian`, `postgres`, `auth`), type (e.g. `architecture-decision`, `debugging`, `research`, `skill-build`), and any named project/tool. Lowercase, hyphenated. Always include `conversation-memory`.

**TL;DR**
1–2 sentences. The single thing worth remembering. If the agent reads nothing else, this should orient it.

**SUMMARY**
3–6 sentences in plain prose. What the conversation was about, what was figured out, where it landed. Concrete.

**KEY FINDINGS** — 3–10 bullets
The substantive outcomes — conclusions reached, facts established, things that now work, approaches chosen. Each finding is a standalone statement of *what is now known or true*, with the specific detail attached. Preserve exact values verbatim.

**OPEN QUESTIONS** — as many as are genuinely open
Unresolved threads, things to decide later, things to test, things to verify. These are the natural re-entry points for a future session — write them as actionable prompts to a future self.

**CORE LINKS & REFERENCES** — all of them
Every URL, repo, file path, doc, tool, library, paper, person, or product referenced — with a one-line note on what each is and why it mattered here. This is high-value for recall; do not drop any.

**SO WHAT — IMPLICATIONS & NEXT ACTIONS** — 3–7 bullets
The consequences and the moves. What this changes, what it unblocks, what to do next. Make them specific and tied to this conversation, not generic advice. Mark clear next actions with a leading `- [ ]` so they render as Obsidian tasks.

**RECALL HOOKS**
A flat list of the entities, keywords, project names, file paths, and synonyms an agent might search on to find this note later. Think like a retrieval index, not a sentence.

### Output Rules
- Markdown only, bulleted lists (not numbered) except where logic requires order
- Preserve exact technical details verbatim — paths, commands, values, versions
- No duplicate points across sections
- No preamble or postamble in the note body — just the sections
- Standalone phrasing throughout: assume zero prior context for the reader

---

## Step 3: Save to Obsidian

Use the Obsidian MCP tools to create the note.

**Target folder:** `Conversation Memory`
If this folder doesn't exist, create it first with `obsidian_create_folder`.

**Filename format:** `YYYY-MM-DD — [Title].md`
Use today's date so notes sort chronologically as a memory log. Strip special characters from the title. If a note with this exact name already exists, append a short disambiguator (e.g. ` (2)`).

**Note template:**

```markdown
---
title: "<Title>"
date: <today's date YYYY-MM-DD>
type: conversation-memory
source: claude-conversation
status: captured
tags: [conversation-memory, <topic/type/project tags>]
entities: [<people, tools, projects, products — for retrieval>]
---

# <Title>

> [!summary] TL;DR
> <1–2 sentence TL;DR>

## Summary

<3–6 sentence prose summary>

## Key Findings

<bulleted list — standalone statements with specifics>

## Open Questions

<bulleted list — written as prompts to a future self>

## Core Links & References

<bulleted list — every link/path/tool with a one-line note>

## So What — Implications & Next Actions

<bulleted list; next actions as - [ ] tasks>

## Recall Hooks

<flat list of keywords, entities, paths, synonyms for search>
```

After saving, confirm to the user with:
- The Obsidian note path
- The title and TL;DR
- Counts: findings, open questions, links, next actions captured
