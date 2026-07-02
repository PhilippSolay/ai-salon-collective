# Commands (Slash Commands)

Reusable command prompts you invoke as `/name`. One `.md` file per command. The filename becomes the command; the body is the prompt, with `$ARGUMENTS` (or `$1`, `$2`, …) filled from what the user types.

## Add one

```bash
cp _template.md changelog.md        # filename = /changelog
```

## Use one

```bash
cp <cmd>.md ~/.claude/commands/                    # personal, /cmd everywhere
cp <cmd>.md /path/to/project/.claude/commands/     # project-scoped
```

## Index

| Command | What it does | Author | Maturity |
|---|---|---|---|
| [`/commit-push-pr`](commit-push-pr.md) | Commit all changes, push, and open a PR in one shot (branches off main first if needed) | [@PhilippSolay](https://github.com/PhilippSolay) | battle-tested |
| [`/go-agentic`](go-agentic.md) | Bootstrap the agentic substrate (slash-command form of the [go-agentic skill](../skills/go-agentic/)) | [@PhilippSolay](https://github.com/PhilippSolay) | tested |
| [`/loop-builder`](loop-builder.md) | Interview → pasteable agent loop prompt (slash-command form of the [loop-builder skill](../skills/loop-builder/)) | [@PhilippSolay](https://github.com/PhilippSolay) | tested |
| [`/remember`](remember.md) | Save the conversation to Obsidian as a recall-optimized note (slash-command form of the [remember-conversation skill](../skills/remember-conversation/)) | [@PhilippSolay](https://github.com/PhilippSolay) | tested |
