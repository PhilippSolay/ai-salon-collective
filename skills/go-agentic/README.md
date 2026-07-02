# 🌱 go-agentic

Bootstrap the **agentic substrate** into any repo — the operating protocol, memory, and
hooks that make a project pleasant to run in Claude Code.

It's opinionated about **not** over-scaffolding. It installs the minimum useful layer and
makes you earn the rest with real signal: a procedure you've run twice, a mistake that's
repeated, a quality dimension you can't test.

---

## What it drops in

**Tier 1 (default — "first 90 minutes"):**

- **`AGENTIC_PLAYBOOK.md`** — the operating protocol: task gate, plan/verify discipline,
  communication style, escalation rules, hard guardrails. Project-agnostic; drops in verbatim.
- **`CLAUDE.md`** — a per-project handbook skeleton (premise, locked decisions, verification
  matrix) that grows from real incidents, not a wishlist written up front.
- **Format-on-save hook** — `.claude/hooks/post-edit-format.sh` + `settings.json` wiring
  (guards each formatter with `command -v`, so missing ones are skipped).
- Empty `.claude/commands/` and `.claude/agents/` as landing pads.

**Tiers 2–4 (explicit ask, one at a time):** a slash command for a repeated procedure · a
subagent for a recurring risk area · an executable gate stub. It pushes back on "just
scaffold everything" — empty subagents and unused commands are dead substrate.

---

## The core idea

> CLAUDE.md is **institutional memory that grows from real incidents**, not a document you
> write once. The flywheel rule: when a reviewer (human or agent) catches something, the rule
> lands in CLAUDE.md → *"Mistakes to never repeat"* as the **first commit** of the fix, before
> the code change. Do that for a few weeks and the project starts defending itself.

The seven layers, in the order signal usually appears:

| # | Layer | When you add it |
|---|-------|-----------------|
| 1 | Operating protocol (`AGENTIC_PLAYBOOK.md`) | Day 1 |
| 2 | Institutional memory (`CLAUDE.md`) | Day 1 |
| 3 | Format-on-save hook | Day 1 (cheap) |
| 4 | Slash commands | After a 3-step sequence has been run twice |
| 5 | Subagents | After a class of mistake has repeated |
| 6 | Executable gates | After the same check has been failed manually twice |
| 7 | Evals | Only for quality you can't measure with tests |

---

## Install

The skill carries a `templates/` folder and an installer that personalizes the playbook
(fills the `{{OPERATOR}}` placeholder from your name / `git config user.name`):

```bash
cp -r skills/go-agentic ~/.claude/skills/
cp commands/go-agentic.md ~/.claude/commands/
bash ~/.claude/skills/go-agentic/install.sh --operator "Your Name"
```

Or copy manually and edit `templates/AGENTIC_PLAYBOOK.md` yourself — replace `{{OPERATOR}}`
with your name and skim §1 (mission) and §3 (communication style), which encode one
operator's preferences and are meant to be tuned.

Restart Claude Code so the skill registers, then in any repo:

```bash
cd ~/code/your-new-project
/go-agentic
```

---

## Usage

```
/go-agentic                    → Tier 1 bootstrap (playbook + CLAUDE.md + format hook)
/go-agentic add a slash command for the deploy sequence   → Tier 2, one layer
```

Or just say *"set up Claude for this project"* / *"make this repo agentic"* and Claude reaches
for the skill. It confirms context first and **never clobbers** an existing `CLAUDE.md`,
`AGENTIC_PLAYBOOK.md`, or `.claude/settings.json` without asking.

---

## Files

```
skills/go-agentic/
├── SKILL.md                         ← operating instructions (load this)
├── README.md                        ← you are here
├── install.sh                       ← copies + personalizes the playbook, chmods scripts
└── templates/
    ├── AGENTIC_PLAYBOOK.md          ← the operating protocol (verbatim into each repo)
    ├── CLAUDE.md                    ← per-project handbook skeleton (placeholders)
    ├── settings.json                ← PostToolUse hook wiring
    ├── post-edit-format.sh          ← auto-format on edit (py/ts/go/rs/swift/sql/json)
    ├── command-template.md          ← Tier 2: first slash command
    ├── agent-template.md            ← Tier 3: first subagent
    └── gate-template.sh             ← Tier 4: first executable gate

commands/go-agentic.md               ← the /go-agentic slash-command shim
```

---

*Contributed by [Philipp Solay](https://solay.cloud).*
