# Reviewer lenses

How to run the human-style review passes (Phase 3c) so they find real defects instead of
agreeing with the author. Three things matter: what the reviewer is *not* allowed to see,
which lens it wears, and how it rates what it finds.

## Redaction discipline (the highest-leverage rule in this skill)

A reviewer that sees the implementer's framing reliably **downgrades severity and shrinks
depth**. It anchors on "the author already thought about this" and starts confirming rather
than attacking. So every Phase-3 reviewer — Codex or internal lens — gets a *redacted*
payload.

**Include:**
- The diff (or full files for tier L/C if the diff hides structure).
- The intent/spec, stated **independently** — what the change is supposed to do, written
  fresh, not lifted from the PR description.
- A first-principles adversarial instruction (the lens prompt below).

**Exclude:**
- The implementer's summary / PR write-up / "what I did and why".
- Commit messages that argue the change is correct.
- Any thinking trace, scratch notes, or "I considered X but…" reasoning.
- Prior reviewers' verdicts (until synthesis — each lens forms its own view first, so you
  get independent signal, not a pile-on).

Rule of thumb: the reviewer should have to **reconstruct** why the code is the way it is. If
it can read the author's justification, it's contaminated.

## The lenses

Run them in their own fresh subagents. Count scales by tier (S=1, M=2, L/C=3), added in this
order so each tier is a superset of the one below.

### 1. Skeptic  (always — S, M, L, C)
Assumes the change is broken until proven otherwise. Hunts: unhandled errors, null/undefined
paths, off-by-one and boundary cases, broken assumptions about inputs, swallowed exceptions,
missing `await`, state that can be observed half-updated. Asks of every line: *"what input
makes this wrong?"*

### 2. Architect  (adds at M, L, C)
Ignores line-level nits; judges whether the change *fits*. Hunts: leaked abstractions, wrong
layer for the logic, coupling that will hurt later, duplicated sources of truth, API/contract
changes that ripple, migrations that aren't reversible, naming that lies about behavior.
Asks: *"in six months, what does this make painful?"*

### 3. Minimalist  (adds at L, C)
Assumes the change is too big. Hunts: code that isn't needed, speculative generality,
abstractions with one caller, options nobody asked for, complexity that doesn't earn its
keep. Asks: *"what can be deleted and still pass every test?"* A blocking finding here is
"this whole module shouldn't exist," not a style note.

### Domain personas (optional swap)
If you maintain domain-specific adversarial personas — e.g. **Skeptical Investor** (is this
worth the risk / does it actually pay off), **Scaling Engineer** (what breaks at 100×),
**Brutal User** (the dumbest/most hostile way someone uses this) — they map cleanly onto the
three slots and are often sharper for product code. Swap them in; keep the count-per-tier the
same.

## Severity rubric

Tag every finding exactly one:

- **blocking** — will cause incorrect behavior, data loss, a security hole, or an outage; or
  makes the change unshippable as-is. Must be resolved (gate-confirmed) before SHIP.
- **important** — real problem that should be fixed but isn't a ship-blocker: missing test
  for a real path, a sharp edge that will bite later, a meaningful perf regression.
- **nit** — style, naming, micro-optimization, preference. Reported, never auto-fixed unless
  the user asks.

Pair severity with **confidence** (high/med/low) at synthesis. Two independent lineages
flagging the same thing → high. A lone low-confidence blocking finding is worth surfacing but
say it's unconfirmed.

## Seven attack surfaces (shared checklist)

Both the Codex adversarial pass and the Skeptic lens should sweep these explicitly — they're
the classes most likely to pass a clean read and fail in production:

1. **Auth / authz** — can the wrong actor reach this? privilege escalation? missing check on
   a new path?
2. **Data loss** — can this drop, overwrite, or corrupt data? partial writes? unbounded
   deletes?
3. **Rollback** — if this half-fails or gets reverted, what's the state? is the migration
   reversible?
4. **Race conditions** — concurrent callers, double-submit, check-then-act gaps, ordering
   assumptions.
5. **Degraded dependencies** — what happens when the DB/API/queue is slow, down, or returns
   garbage? timeouts? retries that stampede?
6. **Version skew** — old client + new server (and vice versa); in-flight requests during
   deploy; schema/format drift.
7. **Observability** — if this breaks at 3am, is there a log/metric/trace to find it? or does
   it fail silently?

For tier C, an unanswered question on any of these is a **blocking** finding until resolved.

## Synthesis note (Phase 3d, Opus)

Merge all lenses + Codex into one ranked list. Dedupe by *defect*, not by wording. Keep
**disagreements visible** — if the Architect says "delete this" and the Skeptic says "this is
fine," surface both; do not auto-resolve. Agreements across lineages raise confidence;
isolated findings keep theirs. Output is one list, no edits.
