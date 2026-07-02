<div align="center">

# 🧠✨ AI Salon — Collective Library

**A shared toolbox of skills, prompts, agents, commands & research**
_by our salon of creators and developers._

Everything here is meant to be **stolen, remixed, and improved.**
If a thing saved you time, add it. If you made it better, send it back.

<br>

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)
[![Style: Claude-Code-first](https://img.shields.io/badge/Claude--Code-first-8A63D2.svg)](STRUCTURE.md)
[![Contributions](https://img.shields.io/badge/contributions-1-orange.svg)](#-the-library)

[**Browse the library**](#-the-library) · [**Quickstart**](#-quickstart) · [**Contribute**](CONTRIBUTING.md) · [**Structure guide**](STRUCTURE.md)

</div>

---

## 📚 The Library

> **Status legend:** 🌱 `draft` — rough but real · ✅ `tested` — used, does what it says · 🛡️ `battle-tested` — relied on in real work

Everything the salon has shared so far. _(Adding something? Drop a row here — see [Contributing](CONTRIBUTING.md).)_

| Contribution | Type | What it does | Author | Status |
|---|---|---|---|---|
| [**loop-builder**](skills/loop-builder/) | 🧩 Skill&nbsp;+&nbsp;⌨️&nbsp;Command | Turns any goal into a safe, stoppable **agent loop prompt** — Trigger · Inspect · Action · Verify · Stop, with hard stopping conditions and a state file. | [@PhilippSolay](https://github.com/PhilippSolay) | ✅ tested |

<sub>⌛ _Be the first to fill an empty shelf — agents, prompts, MCP recipes, guides and research are all wide open._</sub>

---

## 🗂️ Browse by shelf

<table>
<tr>
<td width="50%" valign="top">

### 🧩 [`skills/`](skills/)
Agent Skills — `SKILL.md` folders Claude Code loads on demand.
**`1`** shared

### 🤖 [`agents/`](agents/)
Subagents — focused system prompts + tool scopes.
**`0`** shared · _open_

### ⌨️ [`commands/`](commands/)
Slash commands you invoke as `/name`.
**`1`** shared

### 🔌 [`mcp/`](mcp/)
MCP server recipes — setup + useful tool combos.
**`0`** shared · _open_

</td>
<td width="50%" valign="top">

### 💬 [`prompts/`](prompts/)
Portable prompts for any assistant, by domain:
[development](prompts/development/) · [research](prompts/research/) · [prompting](prompts/prompting/) · [writing](prompts/writing/)
**`0`** shared · _open_

### 📖 [`guides/`](guides/)
Playbooks, how-tos, and lessons learned.
**`0`** shared · _open_

### 🔬 [`research/`](research/)
Paper notes, experiments, model comparisons.
**`0`** shared · _open_

</td>
</tr>
</table>

> Organized **Claude-Code-first** (skills / agents / commands / MCP mirror the `.claude/` layout so you can copy straight in), but prompts and guides stay **portable** across any assistant. Full map: [**STRUCTURE.md**](STRUCTURE.md).

---

## 🚀 Quickstart

Every shelf has a `README.md` index and a `_template` you copy from.

**Use a skill** — copy the folder into your skills dir:

```bash
cp -r skills/loop-builder ~/.claude/skills/                 # personal, everywhere
cp -r skills/loop-builder /path/to/project/.claude/skills/  # project-scoped
```

**Use an agent or command** — drop the file into `~/.claude/agents/` or `~/.claude/commands/` (personal), or the matching `.claude/` dir in your project.

**Use a prompt** — open the file, copy the body, paste into your assistant of choice.

---

## 🤝 Contributing

We curate through **pull requests** with a light review. The 30-second version:

1. Copy the relevant `_template`, fill it in (including the metadata block).
2. Make sure there are **no secrets, API keys, or private data**.
3. Add a row to [The Library](#-the-library) above, open a PR — one contribution per PR.

Full guide + reviewer checklist: [**CONTRIBUTING.md**](CONTRIBUTING.md). Be excellent to each other: [**CODE_OF_CONDUCT.md**](CODE_OF_CONDUCT.md).

---

<div align="center">

Made with 🧠 by the **AI Salon**. Shared under [MIT](LICENSE) — take anything, credit the author.

</div>
