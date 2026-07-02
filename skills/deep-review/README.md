# 🔬 Deep Review

A staged, **gated** review-and-harden pipeline for code changes — for when a single
read-through of the diff isn't enough.

It doesn't just *read* a diff. It gates it with free static checks, attacks it from a
**second model lineage** (Codex), proves it with tests and binary evals, then fixes what it
can inside bounded loops — without runaway token spend.

---

## Why it's different

Most "review this" flows are one model re-reading its own work. That model shares blind
spots with the author and quietly downgrades severity once it sees the rationale. Deep Review
is built around four rules that fix exactly that:

- **The author never grades their own work.** Every review pass runs in a *fresh, redacted*
  context — no implementer summary, no "why I did it this way".
- **Verdicts are grounded in execution, not vibes.** A finding is "resolved" only when a
  gate (test, eval, build, lint) confirms it.
- **Different lineage finds different bugs.** Claude and Codex miss different things — the
  cross-lineage adversarial pass is where real defects surface.
- **Every loop is bounded.** Max 3 attempts per finding-cluster, with a doom-loop guard, so
  an overnight run never becomes a $400 bill.

---

## Rigor scales to blast radius

Phase 0 triages the change into a tier; later phases read that tier so a 12-line bugfix and
a 2,000-line migration don't get the same treatment.

| Tier | Trigger | Reviewers | Codex | Tests | Mutation |
|------|---------|-----------|-------|-------|----------|
| **S** small | ≤ ~50 lines, leaf code | 1 lens | review | touch-up | no |
| **M** medium | ≤ ~400 lines / 1 shared module | 2 lenses | adversarial | extend | sample |
| **L** large | migration / multi-module / API change | 3 lenses | adversarial | author | yes |
| **C** critical | auth, payments, data-destructive | 3 lenses + human sign-off | mandatory | author | yes |

---

## The pipeline

```
Phase 0  Triage & plan        → assign tier, write REVIEW_STATE.json
Phase 1  Static gates         → lint / typecheck / build / security / existing tests
Phase 2  Native diff review   → /code-review in a fresh subagent
Phase 3  Adversarial review   → redact → Codex attack (7 surfaces) → lens personas → synthesize (Opus)
Phase 4  Prove it             → tests + mutation checks + binary evals + coverage delta
Phase 5  Bounded fix loop     → smallest fix → re-run the gate → max 3 attempts/cluster
Phase 6  Verdict & gate       → SHIP only if blocking=0, gates green, evals pass
```

State persists to `REVIEW_STATE.json` after every phase, so a context reset resumes cleanly
mid-pipeline.

---

## Install

```bash
# personal — available in every project
cp -r skills/deep-review ~/.claude/skills/

# or project-scoped
cp -r skills/deep-review /path/to/your/project/.claude/skills/
```

**Optional but recommended:** the [`openai/codex-plugin-cc`](https://github.com/openai/codex-plugin-cc)
plugin for the cross-lineage adversarial pass (Phase 3b). Without it, Deep Review falls back
to a same-lineage Claude subagent and labels the verdict as weaker. Install steps are in
[`references/codex-bridge.md`](references/codex-bridge.md).

---

## Usage

With the skill installed, just ask:

```
deep review this branch
harden this before I merge
tear this diff apart — is it ready to ship?
```

Claude loads the skill, triages the change, and walks the phases. For unattended / overnight
runs, wire `scripts/stop_gate.sh` as a Stop hook so the turn can't end until the review is
genuinely green.

---

## Files

```
skills/deep-review/
├── SKILL.md                      ← the pipeline (load this)
├── README.md                     ← you are here
├── references/
│   ├── codex-bridge.md           ← Codex plugin install, commands, billing, fallback
│   ├── reviewer-lenses.md        ← redaction discipline, lens personas, severity, 7 attack surfaces
│   └── tests-and-evals.md        ← test generation, mutation checks, binary evals, coverage
└── scripts/
    ├── run_evals.py              ← dependency-light binary-eval harness (eval.json → pass/fail)
    └── stop_gate.sh              ← Stop-hook gate for unattended runs
```

Both scripts are stdlib-only (Python 3.8+ / bash) — no packages to install.

---

*Contributed by [Philipp Solay](https://solay.cloud).*
