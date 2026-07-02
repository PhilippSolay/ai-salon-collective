---
name: loop-builder
description: Design a precise, ready-to-run agent loop prompt for any project or task. Use this skill whenever the user says "build me a loop", "create a loop for", "design an agent loop", "make a loop prompt", "I want to loop this", or describes a repetitive agentic task they want to automate. Also trigger when the user references the Loop Library (Forward-Future/loop-library), asks for a Claude Code workflow, or wants to turn a task into a repeatable agentic workflow. This is the go-to skill for turning any goal into a structured, safe, stoppable agent loop prompt.

# --- Salon metadata (ignored by the loader, keeps our library organized) ---
author: PhilippSolay
source: https://signals.forwardfuture.ai/loop-library
created: 2026-07-02
updated: 2026-07-02
tags: [agent-loops, automation, workflows, prompting, claude-code]
tools: [claude-code]
maturity: tested
---

# Loop Builder

Turn any project and goal into a precise, ready-to-run agent loop prompt — modeled on the Forward Future Loop Library pattern.

## What is an agent loop?

An agent loop is **a task with a check**. The agent does work, verifies the result against a fixed criterion, and either continues or stops. The loop prompt is the instruction set that governs this cycle.

Every good loop has five parts:
1. **Trigger** — what starts the loop
2. **Inspect** — what fresh inputs the agent reads
3. **Action** — one bounded, reversible change per cycle
4. **Verify** — the fixed check that determines success (not the agent's opinion)
5. **Stop** — explicit conditions for done, no-op, escalate, and never

---

## How to Run This Skill

### Step 1 — Gather Project Context

Before asking any questions, extract everything already visible in the conversation:
- Project name, type, platform, stack
- Goal the user has stated
- Any constraints or concerns already mentioned
- Loop type preference if stated

Only ask about what's missing. Never re-ask for information already given.

### Step 2 — Interview (5 questions max, one at a time)

Ask only what you need to write a precise loop. Work through these in order, skipping any already answered:

**Q1 — Goal (if not clear)**
"What outcome are you trying to achieve? Describe it in terms of a result you can check — not the process."

**Q2 — Trigger**
"What starts this loop? Options:
- Manual (you run it when needed)
- Scheduled (nightly, weekly, on deploy)
- Event-driven (on PR, on error, on new file)
- Continuous (keep running until done)"

**Q3 — Verify / acceptance check**
"How will you know one cycle of work succeeded? What's the test, benchmark, or check? Be specific — the loop stops based on this, not on Claude's judgment."

**Q4 — Stop conditions**
"When does the loop end? Think about:
- Success gate (what does done look like?)
- No-op condition (when should it stop without changing anything?)
- Budget / iteration limit (max runs, max time, max cost?)
- Escalation (when should it pause and ask for human approval?)"

**Q5 — Forbidden actions**
"Is there anything the agent must never do autonomously? Examples: deploy to production, send messages, delete data, modify auth config."

After each answer, confirm your understanding before the next question. If an answer reveals complexity, ask one follow-up before moving on.

### Step 3 — Classify the Loop

Before writing, identify the loop type:

| Type | Description | Verify method |
|------|-------------|---------------|
| **Goal loop** | Runs until a measurable target is hit | Deterministic check (test passes, metric reached) |
| **Sweep loop** | Processes a known set until exhausted | Inventory shrinks to zero |
| **Quality loop** | Iterates until a quality bar is consistently met | LLM-as-judge or rubric score |
| **Watch loop** | Polls for a condition, acts when triggered | Event or threshold check |
| **Scheduled loop** | Runs on a timer, always finishes and reports | Fixed scope per run |

State the type clearly in your output preamble.

### Step 4 — Write the Loop Prompt

Use this canonical structure. Every section is required. Never omit stopping conditions.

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

### Step 5 — Annotate the Output

After the loop prompt, add a short block:

```
─── LOOP NOTES ────────────────────────────────────

Type: [goal / sweep / quality / watch / scheduled]

Run in: [Claude Code / Codex / Cursor / Devin]
Command: cd ~/code/[project] && claude
Then paste the loop above.

Budget suggestion: [max iterations or time, based on scope]

First run tip: [one thing to watch for or verify on the first run]

To install Loop Library skill in Claude Code:
npx skills add Forward-Future/loop-library --skill loop-library --agent claude-code -g
```

---

## Output Quality Standards

A good loop prompt:
- Has a **stopping condition that does not rely on the agent's own judgment**
- Names **specific files, commands, or checks** — not vague gestures
- Has a **state file** so work survives context resets
- Has a **no-op condition** so the agent stops cleanly when nothing needs doing
- Has **explicit forbidden actions** for any consequential operation
- Is **pasteable as-is** into Claude Code without editing

A bad loop prompt:
- Says "continue until it looks good"
- Has no iteration limit or escalation path
- Allows production deploys, sends, or deletes without human approval
- Omits the state file
- Is so vague the agent has to guess at scope

If the user's goal would produce a bad loop, ask one more clarifying question rather than writing a weak prompt.

---

## Safety Rules (Non-Negotiable)

Always include in every loop:
- A budget/iteration limit
- A no-op stopping condition
- At least one escalation trigger
- At least one forbidden action

Never write a loop that:
- Has unlimited authority ("keep going until done" with no cap)
- Deploys, publishes, or sends externally without human approval
- Modifies auth, permissions, or security config autonomously
- Rewrites agent memory or CLAUDE.md without human review

---

## Example Output (for reference)

**User:** Build me a loop for my Kairos app — sweep every feature before launch and make sure nothing is broken.

**Output:**

```
TRIGGER: Manual — run before declaring Kairos launch-ready.

GOAL: Every user-facing feature passes its acceptance check, no data 
is lost under normal or edge-case conditions, and the app handles 
errors without exposing broken states to users.

───────────────────────────────────────
INSPECT
───────────────────────────────────────
Read the current feature list from /tmp/kairos-loop.md (or create it
from the codebase if it doesn't exist). Identify the next unchecked 
feature. Read its implementation in the source.

───────────────────────────────────────
ACTION
───────────────────────────────────────
Manually exercise the feature as a real user would. Test the happy 
path, then one realistic edge case. Record the result (pass / fail / 
degraded) and the exact steps taken.

───────────────────────────────────────
VERIFY
───────────────────────────────────────
Feature passes when: it completes its intended function without errors,
data loss, or broken UI state. Record pass/fail + evidence in 
/tmp/kairos-loop.md. If fail: trace root cause, fix, retest the same 
feature before marking done.

───────────────────────────────────────
STOPPING CONDITIONS
───────────────────────────────────────
✅ STOP (success) when:
All features in /tmp/kairos-loop.md show [PASS] with evidence.
Produce a LAUNCH READY verdict at the top of the file.

🔁 CONTINUE when:
Any feature remains unchecked, or a fix may have caused a regression.

⏸ NO-OP STOP when:
All features were already passing on last run — no changes needed.

🚫 ESCALATE when:
Any data loss is reproducible. Any auth or session issue is found.
The psychology priority model produces wrong output.

❌ NEVER:
Push to production. Delete user data. Modify environment variables.

───────────────────────────────────────
HANDOFF
───────────────────────────────────────
Finish with: /tmp/kairos-loop.md fully populated with a feature matrix,
evidence per feature, list of fixes made, and a clear 
LAUNCH READY / NOT READY verdict.
```

```
─── LOOP NOTES ────────────────────────────────────
Type: Sweep loop
Run in: Claude Code
Command: cd ~/code/kairos && claude
Budget: max 3 hours or 50 cycles
First run tip: Check the feature list it generates — correct it before 
approving so the sweep covers the right scope.
```
