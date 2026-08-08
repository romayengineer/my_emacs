---
description: Create a new Markdown tutorial/guide explaining a question or topic you have. Example: /new-md how to set up evil mode?
agent: build
---

Create a new Markdown tutorial that answers the question or explains the topic below.

Topic: $ARGUMENTS

Workflow:

1. Read `AGENTS.md` first and respect the project's scope and conventions (this repo documents GNU Emacs and Spacemacs).
2. Load the `new-md` skill (`.opencode/skill/new-md/SKILL.md`) and follow its structure and style rules.
3. If the topic is vague or ambiguous, ask one clarifying question before writing anything.
4. Derive a kebab-case filename from the topic (e.g. "how to set up evil mode" -> `evil-mode-setup.md`). If a docs/guides directory exists, place it there; otherwise write it at the repo root and tell the user you did so.
5. Write the tutorial file following the skill's structure.
6. Report the absolute path of the created file and a one-line summary of what it covers.
