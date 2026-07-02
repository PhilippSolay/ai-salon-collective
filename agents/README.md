# Agents (Subagents)

Specialized assistants with their own system prompt, tool scope, and (optionally) model. Claude Code delegates to them for focused jobs — code review, research sweeps, security audits, etc. One `.md` file per agent.

## Add one

```bash
cp _template.md security-reviewer.md     # filename = agent name
```

Fill the frontmatter (`name`, `description`, optional `tools`/`model`) and write the system prompt in the body. `description` should say *when to delegate to this agent* — that's how the orchestrator picks it.

## Use one

```bash
cp <agent>.md ~/.claude/agents/                     # personal
cp <agent>.md /path/to/project/.claude/agents/      # project-scoped
```

## Index

| Agent | Delegate to it when… | Maturity |
|---|---|---|
| _(none yet)_ | | |
