---
description: Save the current conversation to Obsidian as a recall-optimized memory note (via the remember-conversation skill). Requires an Obsidian MCP server.
argument-hint: "(optional) focus hint — e.g. 'the deployment decisions'"

# --- Salon metadata ---
author: PhilippSolay
created: 2026-06-24
updated: 2026-07-02
tags: [memory, obsidian, notes, recall, knowledge-management]
tools: [claude-code]
maturity: tested
requires: Obsidian MCP server (obsidian_create_note / obsidian_create_folder)
---

> **Slash-command form** of the [`remember-conversation` skill](../skills/remember-conversation/).
> Needs an Obsidian MCP server connected — without it the save step has nowhere to write.

Use the **remember-conversation** skill to capture this entire conversation as a structured
memory note in my Obsidian vault.

Review the full conversation in context, then distill it into a title, tags, summary, key
findings, open questions, core links, and a "so what" (implications + next actions), and save
it to the `Conversation Memory` folder via the Obsidian MCP.

Preserve exact technical specifics verbatim — file paths, commands, config values, versions,
costs. Write everything so it stands alone for an agent with zero prior context.

Focus hint (optional, may be empty): $ARGUMENTS

If a focus hint is provided, weight the distillation toward it but still capture the rest of
the conversation.
