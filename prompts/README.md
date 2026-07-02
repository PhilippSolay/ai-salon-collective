# Prompts

Copy-pasteable prompts that work in **any** assistant. Sorted by domain. These are the portable, tool-agnostic heart of the library.

## Domains

| Folder | For |
|---|---|
| [`development/`](development/) | Coding, debugging, refactoring, reviews, architecture |
| [`research/`](research/) | Literature review, synthesis, fact-checking, analysis |
| [`prompting/`](prompting/) | Meta — prompts that write/improve/critique prompts |
| [`writing/`](writing/) | Drafting, editing, tone, docs, comms |

## Add one

```bash
cp _template.md development/refactor-to-early-returns.md
```

Fill the metadata block, write the prompt in the body, and add an example. If a domain grows past ~5 related prompts with a clear theme, propose a new subfolder in a PR ([growth rules](../STRUCTURE.md#growth-rules-keep-it-from-sprawling)). Until then, use `tags`.

## Convention

Give each prompt a short **"When to use"** line and, where it helps, a filled-in example so people can see the shape of a good input/output.
