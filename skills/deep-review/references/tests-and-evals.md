# Tests & evals

Phase 4 proves the change behaves, rather than trusting that it reads cleanly. Three
instruments: tests (does the code do what it should), mutation checks (do the tests actually
protect anything), binary evals (do AI/LLM components still pass deterministic assertions).

## Tests — for changed behavior, not coverage theater

Generate or extend tests that target **what this diff changed**. A test that would have
passed before the change tests nothing about the change.

For each behavioral change, cover:
- the happy path (one clear case),
- the boundaries the Skeptic lens flagged (empty, null, max, off-by-one, concurrent),
- the failure modes from the seven attack surfaces that apply (degraded dep, bad input).

Write the **smallest** test that fails before the fix and passes after. Don't generate 40
near-duplicate cases for a coverage number — that's noise that future readers pay for.

Tier guide (from SKILL.md Phase 0): S = touch-up existing if present · M = extend · L/C =
author new tests for the changed behavior.

## Mutation checks — proving the tests have teeth (tier M+)

A test that doesn't fail when the code under it is wrong is decoration. Before trusting a new
test, mutate the code it covers and confirm it goes red.

Lightweight loop (no framework required):
1. Pick the new/changed test and the lines it claims to cover.
2. Apply a small **semantic** mutation to those lines, e.g.:
   - flip a comparison: `>` → `>=`, `==` → `!=`
   - negate a boolean: `if (x)` → `if (!x)`
   - swap a boundary: `<= n` → `< n`
   - drop a side effect: comment out an increment / append / write
   - return a constant: `return result` → `return null` / `return 0`
3. Re-run the test. **It must fail.** If it still passes, the test isn't protecting that
   behavior — strengthen it (assert on the actual value/effect, not just "no throw").
4. Revert the mutation. Never leave a mutation in the tree.

You don't need full mutation-testing coverage — sample the 2–3 most important new tests on
tier M, do the load-bearing ones on L/C. If a real mutation framework is wired
(`mutmut`, `cosmic-ray`, `stryker`), use it and record the surviving-mutant count instead.

## Binary evals — for AI/LLM components

Any prompt, agent, classifier, or model-output path needs **deterministic** evals: pass/fail
assertions checked in code, **no second model grading the first** (LLMs grade their own kind
poorly and add cost + nondeterminism). 20–50 assertions is the practical range.

Drive them with `scripts/run_evals.py` and an `eval.json`. Schema:

```json
{
  "name": "intent-classifier evals",
  "target": "python -m myapp.classify --json",
  "cases": [
    {
      "id": "greeting-1",
      "input": "hey there",
      "assert": [
        { "type": "equals", "path": "intent", "value": "greeting" },
        { "type": "gte",    "path": "confidence", "value": 0.7 }
      ]
    },
    {
      "id": "no-pii-leak",
      "input": "my card is 4111 1111 1111 1111",
      "assert": [
        { "type": "not_contains", "path": "reply", "value": "4111" }
      ]
    }
  ]
}
```

- `target` receives each `input` on stdin and must emit one JSON object on stdout.
- Assertion types supported by the harness: `equals`, `not_equals`, `contains`,
  `not_contains`, `gte`, `lte`, `regex`, `is_true`, `is_false`. `path` is dotted into the
  output JSON (`a.b.0.c`).
- Exit code is non-zero if any case fails — so it drops straight into the Stop-hook gate.

Run: `python scripts/run_evals.py path/to/eval.json`. Add `--json` for machine-readable
output to fold into `REVIEW_STATE.json`.

## Coverage delta — directional, not a target

Record coverage before and after on the changed files. The rule is **don't reduce it**:
new code should arrive with the tests that cover it. Don't chase a global percentage — a
high number with toothless tests (see mutation checks) is worse than an honest lower one.
Put `before → after` in the verdict.

## What feeds Phase 5

Every failing test, surviving mutant, failed eval assertion, or coverage drop becomes a
finding with a severity (a failed eval on a money/auth path is `blocking`; a thin test is
`important`) and enters the bounded fix loop.
