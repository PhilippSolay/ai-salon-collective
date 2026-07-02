# Codex bridge

The cross-lineage adversarial pass (Phase 3b) runs on OpenAI Codex via the official
`openai/codex-plugin-cc` plugin. The point is **model-family independence**: Claude and
Codex share blind spots with themselves, not with each other. A second Claude subagent is
a weaker substitute — use it only as a labelled fallback.

## Why a different lineage (not just a fresh Claude)

A fresh Claude subagent fixes *context* contamination (it hasn't seen the implementer's
reasoning). It does **not** fix *model* correlation: the same architecture trained on
overlapping data tends to miss the same classes of bug and rationalize the same shortcuts.
Codex is the cheapest way to get a genuinely decorrelated reviewer. When you fall back to
same-lineage, say so in the verdict and treat its silence as weak evidence.

## Install (one time)

Prereqs: Node 18.18+, and either a ChatGPT subscription (free tier works) or an
`OPENAI_API_KEY`. The plugin inherits `~/.codex/config.toml` if you already use Codex CLI.

```
/plugin marketplace add openai/codex-plugin-cc
/plugin install codex@openai-codex
/reload-plugins
/codex:setup
```

`/codex:setup` walks auth (ChatGPT OAuth or API key) and writes config. Verify with
`/codex:status` — it should report an authenticated account and a reachable model.

## Billing — read before heavy use

Codex commands bill against your **ChatGPT / OpenAI** account, **not** Anthropic. Since the
June 2026 split that stopped Pro/Max subscriptions from covering third-party harness usage,
this is a feature: the heavy adversarial and rescue passes can run on a separate meter while
your Max 20x quota stays for interactive Claude Code work. Practically:

- Routine review → keep on Claude (`/code-review`, lenses).
- One Codex adversarial pass per review (not per finding) → ChatGPT meter.
- `/codex:rescue` only when genuinely stuck → ChatGPT meter, off your Anthropic quota.

The experimental **Review Gate** can drain ChatGPT usage if left looping. Don't wire it into
unattended runs — use the `scripts/stop_gate.sh` Stop-hook (Anthropic side, deterministic)
for gating instead.

## Commands used by this skill

### `/codex:review`
Read-only diff review, single lineage-independent pass. Lighter than adversarial.
- `--base <ref>` — compare against a ref (default `main`).
- `--background` — run async; poll with `/codex:status`, fetch with `/codex:result`.
Use for tier S when you want a second lineage but not the full attack matrix.

### `/codex:adversarial-review`  ← Phase 3b default for M/L/C
Devil's-advocate pass over **seven attack surfaces**: auth, data loss, rollback paths, race
conditions, degraded dependencies, version skew, observability. Read-only — reports, never
edits.
- `--base <ref>` — default `main`.
- `--background` — recommended for large diffs; then `/codex:status` → `/codex:result`.

### `/codex:rescue`  ← Phase 5 escalation only
Full task delegation through the `codex:codex-rescue` subagent — hand it the stuck problem
and it works the fix end to end in its own context.
- `--background` / `--wait` — async vs block.
- `--resume` — continue a prior rescue.
- `--fresh` — ignore prior rescue context, start clean.
Trigger **only** after the bounded fix loop hits its doom-loop guard (same failure signature
twice). Pass the two failed attempts and the failure signatures so it doesn't repeat them.

### Status / results
- `/codex:status` — auth + running background jobs.
- `/codex:result [id]` — fetch a finished background job's output.

## Payload hygiene (carries the Phase 3 redaction rule)

Even though these are slash commands, what reaches Codex still matters. Do **not** lead the
witness: no implementer summary, no "this should be fine" commit prose, no thinking trace in
the working tree the command will read. Give it the diff, the independently-stated intent,
and let it attack. See `reviewer-lenses.md` → Redaction discipline.

## Fallback when the plugin is absent

If `/codex:status` fails or the plugin isn't installed and you can't install it now:

1. Dispatch a **fresh Claude subagent** with the redacted adversarial payload and the seven
   attack surfaces from `reviewer-lenses.md`.
2. Label it in `REVIEW_STATE.json` as `codex_adversarial: "fallback-same-lineage"` and in
   the verdict as *weaker (same-lineage)*.
3. For tier **C**, a same-lineage-only review is **not** sufficient to ship — require the
   real Codex pass or human sign-off.
