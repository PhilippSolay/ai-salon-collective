---
name: large-codebase
description: |
  Scope Claude Code to one part of a large repo or monorepo so context stays small.
  Applies Anthropic's large-codebases playbook: per-directory CLAUDE.md, claudeMdExcludes,
  Read deny rules for generated/vendored code, code-intelligence plugins, worktree
  sparsePaths/symlinkDirectories, additionalDirectories, per-directory skills,
  SessionStart hooks, and the "plan → file" pattern for cross-subsystem work.
  Opinionated and tiered — does NOT scaffold everything at once.
  Use when: starting a new repo with many subsystems, or an existing repo where
  Claude reads too much, CLAUDE.md is sprawling, or context fills before the task is done.
  Triggers: "large codebase", "monorepo setup", "scope claude", "claude reads too much",
  "context bloat", "split CLAUDE.md", "per-directory CLAUDE.md", "sparse worktree",
  "/large-codebase".
allowed-tools: [Read, Write, Edit, Bash, Glob, Grep, AskUserQuestion]

# --- Salon metadata (ignored by the loader, keeps our library organized) ---
author: PhilippSolay
source: https://code.claude.com/docs/en/large-codebases
created: 2026-05-28
updated: 2026-07-02
tags: [monorepo, context-management, claude-md, scaling, worktree, claude-code]
tools: [claude-code]
maturity: tested
---

# large-codebase

Apply the Anthropic large-codebases guide to the current repo. The guide is at
<https://code.claude.com/docs/en/large-codebases>. This skill turns it into a
phased, opinionated rollout so context stays scoped to the task at hand.

## Operating rules

- Run from the **repo root** (`git rev-parse --show-toplevel`). If not in a git repo,
  ask before continuing.
- **Never overwrite** an existing `CLAUDE.md`, `.claude/settings.json`, or
  `.claude/settings.local.json` without confirming. Diff first, ask second.
- **Tier 1 by default.** Only do later tiers when the user names a signal that
  justifies them. Empty per-directory CLAUDE.md files and unused skills are dead
  substrate.
- **Single-tree vs monorepo:** the guide treats them the same — "where an example
  uses `packages/api/`, substitute your own subsystem directory such as
  `src/backend/`." Apply that substitution; don't assume monorepo.
- Settings can be **committed** (`.claude/settings.json`), **personal**
  (`.claude/settings.local.json`, gitignored), or **managed** (org-wide,
  uneditable). Default to committed for repo-wide patterns and personal for
  individual focus choices like `claudeMdExcludes`.

## The ten levers (reference)

| # | Lever                                           | Where                              | When                                                       |
|---|-------------------------------------------------|------------------------------------|------------------------------------------------------------|
| 1 | Per-directory `CLAUDE.md`                       | each subsystem dir                 | when root CLAUDE.md is sprawling or generic                |
| 2 | `claudeMdExcludes`                              | `.claude/settings.local.json`      | directories you never work in                              |
| 3 | `permissions.deny` Read rules                   | `.claude/settings.json`            | checked-in generated/vendored code (.gitignore covers rest)|
| 4 | Code-intelligence plugin                        | `/plugin install …`                | TS/Python/Go/Rust repos; replaces grep with LSP lookups    |
| 5 | `worktree.sparsePaths`                          | `.claude/settings.json`            | worktree workflow + big repo; lists dirs not files         |
| 6 | `worktree.symlinkDirectories`                   | `.claude/settings.json`            | always paired with sparsePaths when `node_modules` is huge |
| 7 | `additionalDirectories` / `--add-dir`           | `.claude/settings.json` / runtime  | when you start from a subdir but need a sibling            |
| 8 | Per-directory skills                            | `<subdir>/.claude/skills/<name>/`  | recurring procedure local to one subsystem                 |
| 9 | Plugins (versioned skill bundles)               | internal marketplace               | when per-dir CLAUDE.md governance breaks down              |
| 10| `SessionStart` hook + MCP code-search index     | `.claude/hooks/` / MCP server      | recommend the right plugin; replace reads with queries     |

## Tiers

- **Tier 1 (default — "first 30 minutes"):** Levers 1, 3, 4, 5+6. Concretely:
  add `permissions.deny` for generated/vendored paths, add worktree sparsePaths +
  node_modules symlink if the repo uses worktrees, install the right
  code-intelligence plugin, and split the root CLAUDE.md if (and only if) the
  audit finds enough heavy subsystems to justify it. Stop there.
- **Tier 2 (on request):** Lever 8 — extract one recurring per-subsystem procedure
  into a co-located skill. Ask which one; don't invent.
- **Tier 3 (on request):** Lever 10 — SessionStart hook that detects the touched
  subsystem from `git status` and prints a one-line hint into Claude's context.
- **Tier 4 (on request):** Lever 9 — package shared skills as an internal plugin.
  Only when the same skill belongs in multiple repos.

If the user says "do everything," push back once: ask which subsystems actually
have enough recurring pain to justify splitting.

## Flow

### Step 1 — Audit

Run in parallel; report in **under 10 lines**:

```bash
git rev-parse --show-toplevel               # confirm repo root
find . -maxdepth 4 -name CLAUDE.md -not -path './.worktrees/*' -not -path './node_modules/*'
ls .claude/ 2>/dev/null                      # existing scaffold
test -f .claude/settings.json && cat .claude/settings.json
# subsystem candidates — adapt the glob to the repo's layout
for d in src/routes/*/ packages/*/ apps/*/ services/*/ 2>/dev/null; do
  [ -d "$d" ] || continue
  lines=$(find "$d" -type f \( -name '*.ts' -o -name '*.tsx' -o -name '*.svelte' -o -name '*.py' -o -name '*.go' -o -name '*.rs' \) -exec cat {} + 2>/dev/null | wc -l)
  printf '%-40s %s\n' "$d" "$lines"
done | sort -k2 -n -r | head -10
cat .gitignore 2>/dev/null | head -20        # what's already excluded
```

Output template (one line each):

```
Repo: <name>     Layout: <monorepo|single-tree>     Subsystems: <N>
Heavy (>1000 LOC): <list>
Existing CLAUDE.md count: <N>     .claude/settings.json: <present|missing>
Worktree workflow: <yes|no>       Primary language(s): <TS|Py|Go|…>
```

### Step 2 — Check if the repo actually justifies the levers

**Default to underreaction.** "Large by directory count" is not the same as "large
by the guide's framing." Most of the levers cost something to maintain. Apply
them only when the audit shows a real signal.

Before asking the user anything, run these gates against the audit:

| Lever                    | Apply only if                                                                                                                                                                |
|--------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| 1 — Per-dir CLAUDE.md    | ≥3 subsystems over ~1000 LOC each AND their conventions actually differ (different stack, different test patterns, different gotchas) AND the root CLAUDE.md has per-subsystem sections you can lift out |
| 2 — `claudeMdExcludes`   | Lever 1 already applied AND at least one subsystem you never touch                                                                                                           |
| 3 — `permissions.deny`   | Tracked generated/vendored code exists, OR `doc/`-like dirs you rarely read but Claude opens during searches                                                                 |
| 4 — Code-intelligence    | Any TS/Python/Go/Rust repo where Claude grep-walks for symbols. **Almost always justified.** Biggest single win.                                                             |
| 5+6 — Worktree sparse    | Worktree workflow is in use AND tree is >50 MB OR has heavy non-code dirs (datasets, fixtures, build caches) you can drop                                                    |
| 7 — `additionalDirectories` | User launches from a subdirectory AND needs sibling access                                                                                                                |
| 8 — Per-dir skills       | A recurring per-subsystem procedure the user can name (not invented)                                                                                                         |
| 9 — Plugins              | Same skill belongs in multiple repos, OR per-dir governance has visibly broken down                                                                                          |
| 10 — SessionStart / MCP  | Plugins or per-dir skills already exist (nothing to recommend otherwise)                                                                                                     |

If **zero levers** pass their gate, say so plainly: "this repo doesn't justify
the guide's levers — your root CLAUDE.md is already doing the right job." Stop.
Don't manufacture work.

If **only Levers 3 and 4** pass (common case), apply them and stop. Don't ask
the user a multi-choice question; just show the diff and propose.

If **Lever 1 passes**, then ask:

> Which subsystems do you actually want their own CLAUDE.md? Audit shows these
> heavy ones with differing conventions: <list>. Pick any/all/none.

Never ask "which lever do you want?" as a generic menu — that pushes the
judgment back on the user when the audit data already answers it.

### Step 3 — Apply chosen levers

For each lever, **show the diff before writing**. Use these patterns:

**Lever 3 — `permissions.deny`** (commit to `.claude/settings.json`):

```json
{
  "permissions": {
    "deny": [
      "Read(./**/dist/**)",
      "Read(./**/build/**)",
      "Read(./**/.svelte-kit/**)",
      "Read(./**/*.generated.*)",
      "Read(./vendor/**)"
    ]
  }
}
```

Pick paths from the audit. Skip ones already in `.gitignore` (those are
filtered from search by default — deny rules only matter for **checked-in**
generated/vendored code, or to block `cat`/`head` against gitignored files
when passed directly).

**Lever 5+6 — worktree** (commit; lists directories not files; always include
`.claude` so the worktree picks up settings/rules/skills from the repo root):

```json
{
  "worktree": {
    "sparsePaths": [".claude", "src", "<other-needed-dirs>"],
    "symlinkDirectories": ["node_modules"]
  }
}
```

Repeat any deny rules in the repo-root `.claude/settings.json` — worktree
sessions load settings from the worktree root (the checked-out copy), not from
the subdirectory the user launched from.

**Lever 4 — code-intelligence**: tell the user to run the right install
command; don't run it for them. TS → `typescript-lsp`, Python → `python-lsp`,
Go → `gopls`, Rust → `rust-analyzer`. To enable for everyone, add to
`enabledPlugins` in project settings.

**Lever 1 — per-directory CLAUDE.md**: only split when the audit shows ≥3
subsystems over ~1000 LOC each, or the root CLAUDE.md has clearly per-subsystem
sections. Write a per-dir file for each heavy subsystem with this template:

```markdown
# <subsystem name>

<one-line purpose>

## Entry points
- Page/route: <path>
- Store: <path>
- API: <path>

## Run / test
- <command>

## Conventions specific to this area
- <gotcha — e.g. "this store normalizes legacy string arrays into StringOrder[]; preserve that shape">
```

Trim the root CLAUDE.md to repo-wide rules only: commit format, naming,
layered structure, git workflow. Each subsystem's owner maintains its file.

**Lever 2 — `claudeMdExcludes`**: put in `.claude/settings.local.json`
(personal), not committed. Use glob patterns starting with `**/`:

```json
{
  "claudeMdExcludes": [
    "**/packages/admin-dashboard/**",
    "**/packages/legacy-*/**"
  ]
}
```

**Lever 8 — per-directory skill**: only when the user names a recurring
procedure. Co-locate under `<subdir>/.claude/skills/<name>/SKILL.md`. Keep
the `description:` line short and front-load keywords a request would contain
("when writing or modifying tests in `<subdir>/`") — descriptions get
shortened when there are many skills, so the first words matter most.

**Lever 10 — SessionStart hook**: a script that reads the dirty subsystem
from `git status --porcelain`, looks up the relevant skills/plugin from a
committed `path-to-plugin.json`, and prints a one-line hint to stdout (which
the hook adds to Claude's context before the first prompt). Don't write the
hook unless the user has plugins or per-dir skills already in place — there's
nothing to recommend otherwise.

### Step 4 — Confirm and stop

After the chosen levers are applied:

1. Show what changed (file list with one-line diffs).
2. State which tier was applied and what the next tier would add.
3. Stop. Do not loop into Tier 2 without explicit ask.

## Two workflow patterns (no setup required)

Mention these once at the end if relevant to the user's situation:

- **Hand cross-subsystem changes to one session.** Updating a shared type and
  every call site in one Claude session keeps the decisions consistent.
  Splitting it across sessions re-derives per package.
- **Save the plan to a markdown file before editing.** Long cross-package
  sessions compact context; the saved plan survives where conversation history
  may not. Pair with `ExitPlanMode` or just write `PLAN.md`.

## Anti-patterns

- **Splitting CLAUDE.md for a 3-file project.** Layering helps when there are
  many subsystems whose conventions actually differ. Otherwise it's overhead.
- **Adding `claudeMdExcludes` for paths in `.gitignore`.** They're already
  filtered. Excludes are for checked-in CLAUDE.md files in areas you don't work.
- **`Read` deny for paths in `.gitignore`.** Same — already covered, except for
  direct `cat <path>` calls. Use deny only for **checked-in** generated/vendored
  code, or where you want defense-in-depth against direct file commands.
- **`sparsePaths` listing individual files.** Lists directories. Root-level
  files (`package.json`, lock files, `tsconfig.base.json`) are always included.
- **Forgetting `.claude` in `sparsePaths`.** Without it, worktrees won't load
  the root `.claude/settings.json`, `.claude/rules/`, or `.claude/skills/`.
- **`additionalDirectories` for skills.** That setting grants file access only;
  it does NOT load skills or CLAUDE.md from the added directory. Use `--add-dir`
  with `CLAUDE_CODE_ADDITIONAL_DIRECTORIES_CLAUDE_MD=1` if you need those too.
- **Promoting to a plugin too early.** Plugins are for when many repos share
  the same conventions or when per-dir governance has broken down. Until then,
  per-dir CLAUDE.md + skills are simpler.

## Reference

- Full guide: <https://code.claude.com/docs/en/large-codebases>
- Memory and CLAUDE.md loading: <https://code.claude.com/docs/en/memory>
- Worktree settings: <https://code.claude.com/docs/en/settings#worktree-settings>
- Read/Edit permission rules: <https://code.claude.com/docs/en/permissions#read-and-edit>
- Skills frontmatter: <https://code.claude.com/docs/en/skills#frontmatter-reference>
- Code-intelligence plugins: <https://code.claude.com/docs/en/discover-plugins#code-intelligence>
