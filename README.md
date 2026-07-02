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
[![Contributions](https://img.shields.io/badge/contributions-6-orange.svg)](#-the-library)

[**Browse the library**](#-the-library) · [**Quickstart**](#-quickstart) · [**Contribute**](CONTRIBUTING.md) · [**Structure guide**](STRUCTURE.md)

</div>

---

## 📚 The Library

> **Status legend:** 🌱 `draft` — rough but real · ✅ `tested` — used, does what it says · 🛡️ `battle-tested` — relied on in real work

Everything the salon has shared so far. _(Adding something? Drop a row here — see [Contributing](CONTRIBUTING.md).)_

| Contribution | Type | What it does | Author | Status |
|---|---|---|---|---|
| [**commit-push-pr**](commands/commit-push-pr.md) | ⌨️ Command | Commit all changes, push, and open a **pull request** in one shot — branches off `main` first if needed. | [@PhilippSolay](https://github.com/PhilippSolay) | 🛡️ battle-tested |
| [**deep-review**](skills/deep-review/) | 🧩 Skill | Staged, **gated** pre-merge pipeline — static gates → cross-lineage (Codex) adversarial review → tests + evals → a bounded fix loop. Rigor scales to blast radius. | [@PhilippSolay](https://github.com/PhilippSolay) | ✅ tested |
| [**go-agentic**](skills/go-agentic/) | 🧩 Skill&nbsp;+&nbsp;⌨️&nbsp;Command | Bootstraps the **agentic substrate** into any repo (playbook + CLAUDE.md skeleton + format hook). Minimum-useful-first — makes you earn the rest with real signal. | [@PhilippSolay](https://github.com/PhilippSolay) | ✅ tested |
| [**large-codebase**](skills/large-codebase/) | 🧩 Skill | Scopes Claude to **one part** of a big repo/monorepo. Audits first, then applies only the context levers the repo actually earns. | [@PhilippSolay](https://github.com/PhilippSolay) | ✅ tested |
| [**loop-builder**](skills/loop-builder/) | 🧩 Skill&nbsp;+&nbsp;⌨️&nbsp;Command | Turns any goal into a safe, stoppable **agent loop prompt** — Trigger · Inspect · Action · Verify · Stop, with hard stopping conditions and a state file. | [@PhilippSolay](https://github.com/PhilippSolay) | ✅ tested |
| [**remember-conversation**](skills/remember-conversation/) | 🧩 Skill&nbsp;+&nbsp;⌨️&nbsp;Command | Distills the conversation into a **recall-optimized memory note** saved to Obsidian — built to be re-loaded by an agent later (needs Obsidian MCP). | [@PhilippSolay](https://github.com/PhilippSolay) | ✅ tested |

<sub>⌛ _Empty shelves are still open — agents, prompts, MCP recipes, guides and research are all wide open._</sub>

---

## 🗂️ Browse by shelf

<table>
<tr>
<td width="50%" valign="top">

### 🧩 [`skills/`](skills/)
Agent Skills — `SKILL.md` folders Claude Code loads on demand.
**`5`** shared

### 🤖 [`agents/`](agents/)
Subagents — focused system prompts + tool scopes.
**`0`** shared · _open_

### ⌨️ [`commands/`](commands/)
Slash commands you invoke as `/name`.
**`4`** shared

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
