# AI Salon — Shared Library

A collective library of **skills, prompts, agents, commands, MCP recipes, guides, and research** for our AI salon of creators and developers.

Everything here is meant to be **stolen, remixed, and improved**. If a thing saved you time, add it. If you made it better, PR it back.

> **Tooling:** organized Claude-Code-first (skills, subagents, slash commands, MCP) but prompts and guides are written to be portable across any assistant (ChatGPT, Cursor, Gemini, …). See [STRUCTURE.md](STRUCTURE.md).

---

## What's in here

| Folder | What it holds |
|---|---|
| [`skills/`](skills/) | Agent Skills — `SKILL.md` folders that Claude Code / Agent SDK load on demand |
| [`agents/`](agents/) | Subagent definitions (specialized system prompts + tool scopes) |
| [`commands/`](commands/) | Slash commands (`/name`) — reusable command prompts |
| [`prompts/`](prompts/) | Portable prompts, sorted by domain: `development/`, `research/`, `prompting/`, `writing/` |
| [`mcp/`](mcp/) | MCP server recipes — configs, setup notes, useful tool combos |
| [`guides/`](guides/) | Longer-form playbooks, how-tos, and learnings |
| [`research/`](research/) | Paper notes, experiments, model comparisons, findings |

Full map and naming rules: **[STRUCTURE.md](STRUCTURE.md)**.

---

## Quickstart

**Browse:** every folder has a `README.md` index and a `_template` you copy from.

**Use a skill in Claude Code** — copy the skill folder into your project or personal skills dir:

```bash
# project-scoped
cp -r skills/<skill-name> /path/to/your/project/.claude/skills/

# or personal, available everywhere
cp -r skills/<skill-name> ~/.claude/skills/
```

**Use an agent or command** — drop the file into `.claude/agents/` or `.claude/commands/` (project) or the matching `~/.claude/` dir (personal).

**Use a prompt** — open the file, copy the body, paste into your assistant of choice.

---

## Contributing

We curate through **pull requests** with a light review. The 30-second version:

1. Copy the relevant `_template`, fill it in (including the metadata block).
2. Make sure there are **no secrets, API keys, or private data**.
3. Open a PR — one contribution per PR keeps review fast.

Full guide + checklist: **[CONTRIBUTING.md](CONTRIBUTING.md)**. Be excellent to each other: **[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)**.

## License

[MIT](LICENSE). By contributing you agree your contribution is shared under it.
