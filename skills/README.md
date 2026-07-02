# Skills

**Agent Skills** — folders containing a `SKILL.md` that Claude Code (and the Agent SDK) load on demand when the task matches the skill's `description`. Think: a packaged capability with instructions, and optionally scripts/assets.

## Add one

```bash
cp -r _template my-skill-name        # kebab-case, this becomes the skill name
```

Then edit `my-skill-name/SKILL.md`:
- `name:` **must equal the folder name** (lowercase, hyphens).
- `description:` is what the model reads to decide when to load it — make it specific about *when to use* and *what it does*.
- Add supporting files (`scripts/`, `references/`, `assets/`) inside the folder if the skill needs them.

## Use one

```bash
cp -r <skill-name> ~/.claude/skills/                    # personal, everywhere
cp -r <skill-name> /path/to/project/.claude/skills/     # project-scoped
```

## Index

<!-- Add your skill: | name | one-line description | maturity | -->
| Skill | What it does | Author | Maturity |
|---|---|---|---|
| [loop-builder](loop-builder/) | Turn any goal into a safe, stoppable agent loop prompt (Trigger·Inspect·Action·Verify·Stop) | [@PhilippSolay](https://github.com/PhilippSolay) | tested |
