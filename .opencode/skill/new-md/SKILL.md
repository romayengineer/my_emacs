---
name: new-md
description: Create a new Markdown tutorial/guide explaining a question or topic. Use when the user runs /new-md, or asks to "make a tutorial", "write a guide", or "explain how to set up X" as a standalone markdown file.
---

# new-md

Creates a single self-contained Markdown tutorial that answers a question or explains a topic.

## When to use

- Triggered by the `/new-md <topic>` command.
- Also use when asked to document "how to ...", "set up ...", or "what is ..." as a standalone Markdown file.

## Behavior

- Read `AGENTS.md` first and respect the project scope (GNU Emacs / Spacemacs docs only; no source code, no build tooling).
- If the topic is vague, ask one clarifying question rather than guessing.
- Derive a kebab-case filename from the topic; e.g. "how to set up evil mode" -> `evil-mode-setup.md`.
- Propose a path instead of creating nested directories ad hoc. If unsure, write to the repo root and tell the user.
- If a file with the target name already exists, extend it or pick a more specific name; do not silently overwrite.

## Tutorial structure

Use these sections, omitting any that don't apply:

1. `# <Title>` — noun-phrase title matching the topic.
2. Intro — 2-3 sentences: what this covers and any prerequisites/assumptions.
3. `## Step-by-step` — numbered, actionable steps with exact commands or config.
4. Config/keybinding snippets as fenced code blocks.
5. `## Verify it works` — how to confirm the setup succeeded.
6. `## Troubleshooting` — common pitfalls (optional).
7. `## References` — links to official Emacs/Spacemacs docs (optional).

## Style

- Concise and imperative; accurate against the current Spacemacs develop branch and the Emacs release it targets. Spacemacs conventions (`SPC` leader key, layers, `dotspacemacs-*` variables) change — verify before writing.
- Use `elisp` for Emacs Lisp snippets, `lisp` for Spacemacs config, `sh` for shell commands.
- Never add content that can't be verified.
