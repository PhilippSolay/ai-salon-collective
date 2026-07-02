# 🔁 Loop Builder

Design precise, ready-to-run **agent loop prompts** for any project — directly in Claude Code.

Built on the [Forward Future Loop Library](https://signals.forwardfuture.ai/loop-library) pattern.

---

## What it does

You tell it what you want to automate. It reads the context already in your conversation, asks up to 5 targeted questions, and outputs a complete, pasteable loop prompt with:

- **Trigger · Inspect · Action · Verify · Stop** structure
- Explicit stopping conditions (success / no-op / escalate / never)
- A state file so work survives context resets
- Loop-type classification and a budget suggestion

---

## Install

This contribution ships in **two forms** — pick whichever fits how you work. They produce the same result.

### As a Skill (Claude reaches for it automatically)

```bash
# personal — available in every project
cp -r skills/loop-builder ~/.claude/skills/

# or project-scoped
cp -r skills/loop-builder /path/to/your/project/.claude/skills/
```

### As a slash command (explicit `/loop-builder`)

```bash
# personal
cp commands/loop-builder.md ~/.claude/commands/

# or project-scoped
cp commands/loop-builder.md /path/to/your/project/.claude/commands/
```

---

## Usage

```
/loop-builder                              → starts fresh, asks goal first
/loop-builder nightly error triage         → skips goal Q, jumps to trigger
/loop-builder launch sweep for my app      → enough context to write fast
```

Or, with the skill installed, just describe the repetitive task ("build me a loop for…") and Claude loads it on its own. The more context you give upfront, the fewer questions it asks.

---

## Loop types it produces

| Type | When to use |
|------|-------------|
| **Goal loop** | Hit a measurable target (100% test coverage, sub-50ms load) |
| **Sweep loop** | Process a known set until exhausted (feature audit, BOM check) |
| **Quality loop** | Iterate until a rubric passes (LLM-as-judge) |
| **Watch loop** | Poll for a condition, act when triggered |
| **Scheduled loop** | Fixed scope, runs on a timer, always reports |

---

## Pairs well with the Loop Library

49 pre-built loops you can reference or adapt:

```bash
npx skills add Forward-Future/loop-library --skill loop-library --agent claude-code -g
```

Then: `/loop-library find me a loop for [task]`

---

## Files

```
skills/loop-builder/
├── SKILL.md      ← the skill definition (load this)
└── README.md     ← you are here

commands/loop-builder.md   ← the /loop-builder slash-command form
```

---

*Contributed by [Philipp Solay](https://solay.cloud) · adapts the Forward Future Loop Library pattern.*
