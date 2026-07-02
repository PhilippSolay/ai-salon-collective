# Contributing

Thanks for adding to the salon library. The goal is **low friction, high trust, no secrets**. Read the 2-minute version below; the checklist at the bottom is what a reviewer actually looks at.

---

## The flow

1. **Branch** off `main`: `git checkout -b add/<short-name>`.
2. **Copy the template.** Each folder has a `_template` — start from it so metadata and shape are consistent.
3. **Fill it in**, including the [metadata block](STRUCTURE.md#metadata-block-required-on-every-contribution). Set `maturity` honestly.
4. **Scrub secrets** (see below). This is the one hard rule.
5. **Index it.** Add a row to **The Library** table in [README.md](README.md#-the-library) and to the folder's own `README.md` index.
6. **One contribution per PR.** Keeps review fast and history clean. Small is beautiful.
7. **Open a PR.** Fill the PR template. One approval → merge to `main` (protected branch).

Improving someone else's artifact? Same flow — edit it, bump `updated`, add yourself to `author` (e.g. `alice, then bob`). Credit compounds.

---

## The one hard rule: no secrets

Before every PR, confirm:

- [ ] No API keys, tokens, passwords, or connection strings — real **or** realistic-looking.
- [ ] No private URLs, internal hostnames, customer names, or personal data.
- [ ] `.env` files, credentials, and local config stay out (they're in [`.gitignore`](.gitignore)).
- [ ] Placeholders use obvious fakes: `sk-YOUR_KEY_HERE`, `https://your-instance.example.com`.

If a secret ever lands in a commit, tell the group immediately and **rotate it** — git history is forever, deleting the file is not enough.

---

## Quality bar (guidance, not gatekeeping)

We'd rather have a rough-but-real `draft` than nothing. That said, a good contribution:

- **Does one thing** and says clearly when to use it (and when not to).
- **Stands alone** — a reader with no context can use it. Include an example input/output where it helps.
- **Names things well** — `kebab-case`, descriptive, matches [naming conventions](STRUCTURE.md#naming-conventions).
- **Is honest about maturity** — `draft` / `tested` / `battle-tested`.
- **Links, doesn't duplicate** — point to related artifacts instead of copy-pasting them.
- **Attributes borrowed work** — if you adapted something external, credit the source and check its license is compatible with MIT.

---

## Reviewer checklist

A reviewer approves when:

- [ ] Lands in the right folder ([what goes where](STRUCTURE.md#what-goes-where)).
- [ ] Metadata block present and complete.
- [ ] **No secrets / private data.** ← blocking.
- [ ] Naming follows conventions; filename matches invocable name (for skills/agents/commands).
- [ ] Skills: `SKILL.md` `name` matches the folder name.
- [ ] Reads clearly; a stranger could use it.
- [ ] Listed in [The Library](README.md#-the-library) + the folder's README index.
- [ ] One contribution, scoped PR.

CRITICAL (secrets, broken skill that could damage a repo) blocks merge. Everything else is a comment, not a gate — leave it better, ship it.

---

## Licensing of contributions

By contributing, you agree your contribution is licensed to the group under the repo's [MIT license](LICENSE), and that you have the right to share it. Don't upload proprietary or employer-owned material you can't relicense.
