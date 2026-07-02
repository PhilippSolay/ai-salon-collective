---
description: Design a precise, ready-to-run agent loop prompt for any project or task. Walks you through questions and outputs a pasteable loop.
argument-hint: "[goal or task description] — e.g. 'launch readiness sweep' or 'nightly error triage'"

# --- Salon metadata ---
author: PhilippSolay
source: https://signals.forwardfuture.ai/loop-library
created: 2026-07-02
updated: 2026-07-02
tags: [agent-loops, automation, workflows, prompting]
tools: [claude-code]
maturity: tested
---

> **Same behavior, slash-command form.** This is the `/loop-builder` command version of the
> [`loop-builder` skill](../skills/loop-builder/). Use the command for an explicit invocation with
> arguments; use the skill if you want Claude to reach for it automatically. Keep the two in sync.

# Loop Builder

Turn any goal into a precise, ready-to-run agent loop prompt — modeled on the Forward Future Loop Library pattern (signals.forwardfuture.ai/loop-library).

An agent loop is **a task with a check**. The agent does work, verifies the result against a fixed criterion, and either continues or stops.

Every good loop has five parts:
1. **Trigger** — what starts the loop
2. **Inspect** — what fresh inputs the agent reads
3. **Action** — one bounded, reversible change per cycle
4. **Verify** — the fixed check that determines success (not the agent's opinion)
5. **Stop** — explicit conditions for done, no-op, escalate, and never

---

## Step 1 — Extract Context

Read $ARGUMENTS and the current conversation. Extract without asking:
- Project name, type, platform, stack
- Goal already stated
- Constraints or concerns already mentioned
- Loop type preference if stated

Only ask about what's genuinely missing.

---

## Step 2 — Interview (5 questions max, one at a time)

Work through these in order. Skip any already answered from context.

**Q1 — Goal (if not clear)**
"What outcome are you trying to achieve? Describe it as a result you can check — not the process."

**Q2 — Trigger**
"What starts this loop?
- Manual (you run it when needed)
- Scheduled (nightly, weekly, on deploy)
- Event-driven (on PR, on error, on new file)
- Continuous (keep running until done)"

**Q3 — Verify / acceptance check**
"How will you know one cycle succeeded? What's the test, benchmark, or check? Be specific — the loop stops based on this, not Claude's judgment."

**Q4 — Stop conditions**
"When does the loop end?
- Success gate (what does done look like?)
- No-op condition (when to stop without changing anything?)
- Budget / iteration limit (max runs, time, cost?)
- Escalation (when to pause and ask for human approval?)"

**Q5 — Forbidden actions**
"Is there anything the agent must never do autonomously? (e.g. deploy to production, send messages, delete data, modify auth)"

Confirm your understanding after each answer. Ask one follow-up if an answer reveals complexity.

---

## Step 3 — Classify the Loop

Before writing, identify the type:

| Type | Description | Verify method |
|------|-------------|---------------|
| **Goal loop** | Runs until a measurable target is hit | Deterministic check (test passes, metric reached) |
| **Sweep loop** | Processes a known set until exhausted | Inventory shrinks to zero |
| **Quality loop** | Iterates until a quality bar is consistently met | LLM-as-judge or rubric score |
| **Watch loop** | Polls for a condition, acts when triggered | Event or threshold check |
| **Scheduled loop** | Runs on a timer, always finishes and reports | Fixed scope per run |

State the type in your output preamble.

---

## Step 4 — Write the Loop Prompt

Use this exact structure. Every section is required. Never omit stopping conditions.

```
TRIGGER: [when/what starts this]

GOAL: [the measurable end state — one sentence, specific enough to verify]

───────────────────────────────────────
INSPECT
───────────────────────────────────────
[What fresh inputs the agent reads at the start of each cycle.
Be specific: which files, logs, APIs, state file, database tables.]

───────────────────────────────────────
ACTION
───────────────────────────────────────
[One bounded action per cycle. Name exactly what may be changed.
Prefer reversible actions. Scope it tightly.]

───────────────────────────────────────
VERIFY
───────────────────────────────────────
[The fixed acceptance check. Run this after every action.
This check — not the agent's assessment — determines progress.
Record result and evidence in /tmp/[project]-loop.md.]

───────────────────────────────────────
STOPPING CONDITIONS
───────────────────────────────────────
✅ STOP (success) when:
[Explicit success gate]

🔁 CONTINUE when:
[When to run another cycle]

⏸ NO-OP STOP when:
[When to stop without making changes]

🚫 ESCALATE (pause, ask human) when:
[Conditions that require approval before proceeding]

❌ NEVER:
[Forbidden actions — hard limits the agent cannot override]

───────────────────────────────────────
HANDOFF
───────────────────────────────────────
Finish with: [what artifact, PR, report, or state file to produce]
State file: /tmp/[project]-loop.md — record goal, cycles run,
evidence per cycle, blockers, and final verdict.
```

---

## Step 5 — Add Loop Notes

After the loop prompt, always append:

```
─── LOOP NOTES ─────────────────────────────────────

Type: [goal / sweep / quality / watch / scheduled]

Run in: Claude Code
Command: cd ~/code/[project] && claude
Then paste the loop above.

Budget suggestion: [max iterations or time]

First run tip: [one thing to watch on the first run]

Loop Library reference: signals.forwardfuture.ai/loop-library
Install skill: npx skills add Forward-Future/loop-library --skill loop-library --agent claude-code -g
```

---

## Quality Standards

**Good loop:** stopping condition independent of agent judgment · names specific files/commands/checks · has a state file · has a no-op condition · has explicit forbidden actions · pasteable as-is.

**Bad loop:** "continue until it looks good" · no iteration limit · allows production deploys without approval · omits the state file · so vague the agent must guess scope.

If the goal would produce a bad loop, ask one more clarifying question rather than write a weak prompt.

---

## Safety Rules (Non-Negotiable)

Every loop must include:
- A budget/iteration limit
- A no-op stopping condition
- At least one escalation trigger
- At least one forbidden action

Never write a loop that has unlimited authority, deploys/publishes/sends externally without human approval, modifies auth or security config autonomously, or rewrites CLAUDE.md without human review.
