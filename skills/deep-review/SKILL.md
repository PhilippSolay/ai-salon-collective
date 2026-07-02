---
name: deep-review
description: Run a staged, gated review-and-harden pipeline on a code change before it ships — static gates, fresh-subagent diff review, cross-lineage adversarial review (Codex), test generation with mutation checks, binary evals, and a bounded fix loop. Use this whenever the user asks to "review", "deep review", "harden", "pre-merge check", "is this ready to ship", "tear this apart", "find what's broken", or wants a second opinion on a diff/PR/branch — and especially for complex, multi-file, or high-blast-radius changes where a single read-through is not enough. Prefer this over an ad-hoc read whenever tests, evals, Codex review, or a fix loop are in scope.
compatibility: Claude Code (Sonnet for execution, Opus for planning/synthesis). Optional but recommended — the openai/codex-plugin-cc plugin for cross-lineage review; a git repo with a runnable test suite; node/python toolchain for lint/typecheck/build.

# --- Salon metadata (ignored by the loader, keeps our library organized) ---
author: PhilippSolay
created: 2026-06-12
updated: 2026-07-02
tags: [code-review, testing, evals, pre-merge, quality, claude-code]
tools: [claude-code]
maturity: tested
---

# Deep Review

A pre-merge review pipeline for complex changes. It does not just *read* a diff — it
gates it, attacks it from a second model lineage, proves it with tests and evals, then
fixes what it can within bounded loops. The design goal is to catch what a single
same-model read-through misses, without runaway token spend.

## Core principles (read these once, apply them everywhere)

1. **The author never grades their own work.** Every review pass runs in a *fresh
   context* that has not seen the implementation reasoning. Same-model self-review is a
   documented anti-pattern: a reviewer that sees the implementer's summary or rationale
   reliably downgrades severity and shrinks review depth. See `references/reviewer-lenses.md`
   → "Redaction discipline". This is the single highest-leverage rule here.

2. **Verdicts are grounded in execution, not vibes.** A finding is "resolved" only when a
   gate (test, eval, build, lint) confirms it — never on the agent's own say-so.

3. **Different lineage finds different bugs.** Claude and Codex have *correlated blind
   spots* with themselves but not with each other. Adversarial cross-review is where the
   real defects surface. See `references/codex-bridge.md`.

4. **Every loop is bounded.** Max 3 attempts per finding-cluster. If the same failure
   recurs twice, stop and escalate — don't write "the first fix wearing a hat". Unbounded
   loops are how an overnight run becomes a $400 bill.

5. **Rigor scales to blast radius.** A 12-line bugfix and a 2,000-line migration do not
   get the same treatment. Phase 0 triages; later phases read that tier.

## Model routing

- **Sonnet** — execution: running gates, generating tests, applying fixes.
- **Opus** — planning the review plan, and *synthesis* (deduping/ranking findings across
  reviewers into one verdict). Synthesis is judgment-heavy; spend Opus there.
- **Codex** (`/codex:*`) — the cross-lineage adversarial pass and, when stuck,
  `/codex:rescue`. Charges your ChatGPT plan, not Anthropic — useful for offloading heavy
  passes given the Jun 2026 CLI/SDK billing split.

---

## Phase 0 — Triage & plan

Establish scope before spending review tokens.

1. Resolve the change set: `git diff --stat <base>...HEAD` (default base `main`). Capture
   files touched, net lines, and **blast radius** (shared modules? auth? data writes?
   migrations? public API? money?).
2. Assign a **tier**:

   | Tier | Trigger | Reviewers | Codex | Tests | Evals | Mutation |
   |------|---------|-----------|-------|-------|-------|----------|
   | **S** small | ≤ ~50 lines, leaf code, no blast radius | 1 lens (Skeptic) | review | touch-up | if exists | no |
   | **M** medium | ≤ ~400 lines or 1 shared module | 2 lenses (+Architect) | adversarial | extend | yes | sample |
   | **L** large | migration / multi-module / API change | 3 lenses (+Minimalist) | adversarial | author | yes | yes |
   | **C** critical | auth, payments, data-destructive, irreversible | 3 lenses + human sign-off | adversarial, mandatory | author | yes | yes |

3. Write `REVIEW_STATE.json` (schema below) so the run is resumable and survives a context
   reset mid-pipeline. Update it after every phase.
4. State the plan to the user in 3–4 lines (tier, what will run, est. cost). For tier C,
   get an explicit go-ahead before mutating anything.

---

## Phase 1 — Static gates (cheap, deterministic, first)

Never spend review-model tokens on a diff that fails a free check. Run, in order, and
**stop on the first hard failure** (report it, offer to fix, don't proceed to Phase 2):

- format / lint  (e.g. `prettier --check`, `eslint`, `ruff`)
- typecheck      (`tsc --noEmit`, `mypy`)
- build          (project build command)
- security       (`npm audit`, `pip-audit`, `semgrep` if configured)
- **existing test suite** — must be green on the changed code before review begins

Record each as `pass | fail | skipped(reason)` in state. These are the deterministic floor
that all later "resolved" claims are grounded against (principle 2).

---

## Phase 2 — Native diff review (fresh subagent)

Run the bundled review in an uncontaminated context:

```
/code-review
```

This reviews the current diff for bugs in a fresh subagent and returns findings. If you
need the review checked against the *plan/spec* rather than just the diff, write the prompt
yourself and dispatch a subagent — but **do not paste the implementation summary into it**
(principle 1). Tag every finding `blocking | important | nit` and carry it into state.

---

## Phase 3 — Adversarial cross-lineage review (the differentiated layer)

This is where defects actually surface. Two independent passes, then synthesize.

**3a. Redact, then attack.** Build the reviewer payload from `references/reviewer-lenses.md`
→ "Redaction discipline": the diff + the *spec/intent stated independently* + a
first-principles adversarial prompt. **Exclude** the implementer's summary, commit messages
that explain rationale, and any thinking trace.

**3b. Codex adversarial pass** (different model family). If the plugin is installed:

```
/codex:adversarial-review --base main
```

Covers seven attack surfaces (auth, data loss, rollbacks, race conditions, degraded
dependencies, version skew, observability). Read-only — it reports, it does not edit. For
big diffs add `--background` and poll `/codex:status` / `/codex:result`. If the plugin is
**not** installed, fall back to a fresh-context Claude subagent flagged as *weaker
(same-lineage)* — note this in the verdict. Full command reference + install in
`references/codex-bridge.md`.

**3c. Internal lens personas**, count per tier (S=1, M=2, L/C=3). Use the lenses in
`references/reviewer-lenses.md` (Skeptic → Architect → Minimalist). If you maintain
domain personas (Skeptical Investor / Scaling Engineer / Brutal User), swap them in — each
runs in its own fresh subagent.

**3d. Synthesize (Opus).** Merge all reviewers' findings. Dedupe. For each, attach
`severity (blocking|important|nit)` × `confidence (high|med|low)`. Note agreements
(multiple lineages → high confidence) and conflicts (surface both, don't auto-pick). Output
is a single ranked findings list. No edits in this phase.

---

## Phase 4 — Prove it: tests & evals

A clean-reading diff can still be wrong. Verify behavior.

- **Tests** — generate or extend tests for the *changed behavior* (not coverage theater).
  For tier M+, **mutation-check** the new tests: a test that doesn't fail when you mutate
  the code under it is not protecting anything. See `references/tests-and-evals.md`.
- **Evals** — for any AI/LLM-output component (prompts, agents, classifiers), run binary
  evals: deterministic pass/fail assertions, no secondary model call. Use
  `scripts/run_evals.py` with an `eval.json`. 20–50 assertions is the practical range.
- **Coverage delta** — changed lines should not *lower* coverage. Record before/after.

Failures here become findings and feed Phase 5.

---

## Phase 5 — Bounded fix loop

Address `blocking` first, then `important`. `nit` is reported, not auto-fixed unless asked.

Loop, per finding-cluster:

1. Apply the smallest correct fix (Sonnet).
2. Re-run the relevant Phase-1 gate **and** the Phase-4 test/eval that proves it.
3. Grounding check: did the *gate* go green? If yes → resolved. If no → attempt += 1.
4. **Bounds:** max 3 attempts/cluster. **Doom-loop guard:** if two attempts produce the
   same failure signature, STOP that cluster — do not try a third variant. Escalate via
   `/codex:rescue "<the stuck problem>"` (fresh context, off your Anthropic quota) or hand
   it to the user with the two attempts and why they failed.

Re-running the full suite after each cluster is wasteful; re-run the *targeted* check, then
one full Phase-1 sweep at the end.

---

## Phase 6 — Verdict & gate

Emit the report (format below). The change **ships** only if: all `blocking` resolved,
Phase-1 gates green, Phase-4 evals pass, coverage not reduced. Otherwise: `BLOCKED` with the
open items.

For unattended / overnight runs, wire the gate deterministically instead of trusting the
turn to end correctly:
- **Stop hook** — a script that exits non-zero until `blocking == 0 && gates green`. Claude
  Code blocks the turn from ending until it passes (force-ends after 8 blocks, so no hang).
  Starter: `scripts/stop_gate.sh`.
- **`/goal`** — set "no blocking findings and suite green" as a goal condition; a separate
  evaluator re-checks it every turn until it holds.

---

## REVIEW_STATE.json

Persist after every phase so a context reset resumes cleanly mid-pipeline.

```json
{
  "base": "main",
  "head_sha": "…",
  "tier": "L",
  "blast_radius": ["auth", "db-migration"],
  "phase": 5,
  "gates": { "lint":"pass","typecheck":"pass","build":"pass","security":"pass","tests":"pass" },
  "reviewers": { "code_review":"done","codex_adversarial":"done","lenses":["skeptic","architect","minimalist"] },
  "findings": [
    { "id":"F1","severity":"blocking","confidence":"high","surface":"race-condition",
      "where":"src/queue.ts:88","sources":["codex","architect"],"status":"resolved","attempts":2 }
  ],
  "coverage": { "before": 71.4, "after": 73.0 },
  "verdict": "BLOCKED",
  "open_blocking": ["F4"]
}
```

## Verdict report format

ALWAYS emit this structure:

```markdown
# Deep Review — <tier> — <verdict: SHIP | BLOCKED>
**Change:** <files>, <net lines>, blast radius: <…>

## Blocking (<n>)
- [F#] <surface> @ <file:line> — <one line> — sources: <claude/codex/lens> — conf: <h/m/l> — <status>

## Important (<n>)
- …

## Nits (<n>)  (collapsed)

## Tests & evals
- new/changed tests: <n> (mutation-checked: y/n) · evals: <pass/total> · coverage: <before>→<after>

## Disagreements
- <where reviewers conflicted — both views, no auto-pick>

## Gate
SHIP / BLOCKED — <reason>. Open: <ids>
```

## Cost & stopping discipline

- Run Phase 1 before any review model. Most bad diffs die free.
- One Codex adversarial pass per review, not per finding. Background big ones.
- Synthesis once (Opus), not after every reviewer.
- Hard stop at the tier's reviewer count and the 3-attempt fix bound. State the running cost
  estimate in the verdict so the user can see what the pass cost.

## Reference files

- `references/codex-bridge.md` — Codex plugin install, every command + flags, billing, fallback.
- `references/reviewer-lenses.md` — redaction discipline, lens personas, severity rubric, attack surfaces.
- `references/tests-and-evals.md` — test generation, mutation checks, binary evals, coverage gates.
- `scripts/run_evals.py` — dependency-light binary-eval harness (eval.json → pass/fail).
- `scripts/stop_gate.sh` — Stop-hook gate for unattended runs.
