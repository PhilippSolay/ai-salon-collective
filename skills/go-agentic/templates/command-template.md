<!--
  Slash command template. Save to .claude/commands/<verb>.md in the project.

  Rules:
  - Only write this when you've run the same 3-step procedure by hand at least TWICE.
  - The command is muscle memory, not aspiration. It must already work end-to-end.
  - Exit-code semantics matter: downstream commands rely on non-zero to halt.
  - Reference scripts in the repo, not inline bash blobs over ~10 lines.

  Replace placeholders below and delete this comment block.
-->

{{ONE_LINE_PURPOSE — what this command does, no fluff.}}

Steps:
1. `{{first command}}`
2. If step 1 succeeds, run `{{second command}}`
3. Report: {{what to surface to the user}}

Exit-code semantics:
- **0** — {{success condition}}
- **non-zero** — {{failure condition; what to do; whether downstream gates should halt}}

On success:
- {{what to print, e.g. headline metric, link to artifact}}

On failure:
- {{which file/log to surface}}
- {{the recommended fix, or the next diagnostic step}}
- {{whether to halt or proceed; if halt, say so explicitly}}

Reminders / known gotchas:
- {{anything that has bitten this command before}}
