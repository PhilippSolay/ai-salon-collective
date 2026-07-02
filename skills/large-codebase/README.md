# 🗺️ large-codebase

Scope Claude Code to **one part** of a large repo or monorepo so context stays small and the
model stops reading files it doesn't need.

It turns [Anthropic's large-codebases guide](https://code.claude.com/docs/en/large-codebases)
into a **phased, opinionated rollout** — and, crucially, it *underreacts*. "Large by directory
count" is not the same as "large by the guide's framing", and most of the levers cost
something to maintain. This skill applies them only when your repo actually shows the signal.

---

## The problem it solves

- Claude greps and reads across the whole tree, filling context before the task starts.
- The root `CLAUDE.md` has sprawled into per-subsystem sections nobody reads in full.
- Worktrees drag in `node_modules` / build caches / datasets you never touch.
- Context fills before the task is done.

---

## The ten levers

It audits the repo, then applies only the levers that pass a gate:

| # | Lever | When |
|---|-------|------|
| 1 | Per-directory `CLAUDE.md` | ≥3 heavy subsystems whose conventions actually differ |
| 2 | `claudeMdExcludes` | subsystems you never touch |
| 3 | `permissions.deny` Read rules | checked-in generated/vendored code |
| 4 | Code-intelligence plugin (LSP) | **almost always** — biggest single win for TS/Py/Go/Rust |
| 5+6 | Worktree `sparsePaths` + `symlinkDirectories` | worktree workflow + a big or heavy tree |
| 7 | `additionalDirectories` / `--add-dir` | launching from a subdir but needing a sibling |
| 8 | Per-directory skills | a recurring per-subsystem procedure you can name |
| 9 | Plugins (versioned skill bundles) | the same skill belongs in multiple repos |
| 10 | `SessionStart` hook + MCP code-search | to auto-hint the touched subsystem |

---

## Tiers

- **Tier 1 (default — "first 30 minutes"):** levers 3, 4, 5+6, and 1 *only if* the audit
  justifies it. If **zero** levers pass their gate, it says so plainly and stops — no
  manufactured work.
- **Tier 2–4 (on request):** per-directory skill · SessionStart hint hook · internal plugin.

Every change is shown as a **diff before writing**, and it never overwrites an existing
`CLAUDE.md` or settings file without confirming.

---

## Install

```bash
# personal — available in every project
cp -r skills/large-codebase ~/.claude/skills/

# or project-scoped
cp -r skills/large-codebase /path/to/your/project/.claude/skills/
```

---

## Usage

Run it from the repo root and let it audit first:

```
scope claude to this monorepo
claude keeps reading too much in this repo
split my CLAUDE.md — it's gotten huge
set up sparse worktrees for this
```

It reports the audit in under 10 lines (layout, heavy subsystems, existing scaffold,
worktree usage, primary language) and proposes only the levers your repo earns.

---

## Files

```
skills/large-codebase/
├── SKILL.md      ← the audit + tiered rollout (load this)
└── README.md     ← you are here
```

No scripts — it works through Read/Edit/Bash on your repo and links to the canonical
Anthropic docs for each lever.

---

*Contributed by [Philipp Solay](https://solay.cloud) · built on Anthropic's
[large-codebases guide](https://code.claude.com/docs/en/large-codebases).*
