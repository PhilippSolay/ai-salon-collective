# 🧠 Remember Conversation

Turn the conversation you just had into a structured **memory note** saved to your Obsidian
vault — built to be re-found and re-loaded by an *agent* later, not just skimmed by a human.

The failure mode it prevents: a vague summary that reads fine but loses the one config value,
file path, or rejected approach you actually needed to recall after the context window closed.

---

## What it captures

A three-step pipeline — **review** the whole conversation → **distill** → **save**:

- **TL;DR** — the single thing worth remembering
- **Summary** — concrete prose, where it landed
- **Key findings** — standalone statements with exact values preserved verbatim
- **Open questions** — written as re-entry prompts to a future self (rendered as tasks)
- **Core links & references** — every URL, repo, file path, tool, person referenced
- **So what** — implications + next actions (as Obsidian `- [ ]` tasks)
- **Recall hooks** — a flat retrieval index of keywords / entities / paths / synonyms

The note is saved to a `Conversation Memory` folder as `YYYY-MM-DD — [Title].md`, with YAML
frontmatter (`tags`, `entities`) so it's findable by search later.

---

## Requirements

> **Needs an [Obsidian MCP](https://github.com/topics/obsidian-mcp) server connected.** The
> save step calls `obsidian_create_note` / `obsidian_create_folder` — without an Obsidian MCP
> server, the distillation still runs but there's nowhere to write it. Point it at any Obsidian
> vault (or swap the save step for another notes MCP if you prefer).

---

## Install

```bash
# As a skill (Claude reaches for it automatically)
cp -r skills/remember-conversation ~/.claude/skills/

# As a slash command (explicit /remember)
cp commands/remember.md ~/.claude/commands/
```

---

## Usage

```
/remember                              → capture the whole conversation
/remember the deployment decisions     → weight the distillation toward that, still capture the rest
```

Or just say *"remember this conversation"* / *"save this chat to my vault"* and the skill loads
on its own. It confirms back with the note path, title, TL;DR, and counts of what it captured.

---

## Files

```
skills/remember-conversation/
├── SKILL.md      ← the distill + save pipeline (load this)
└── README.md     ← you are here

commands/remember.md   ← the /remember slash-command form
```

---

*Contributed by [Philipp Solay](https://solay.cloud).*
