---
description: Create a git commit with a message that is a bullet list of the important changes, per file.
agent: build
---

Create a git commit whose message is a bullet list of the important changes made, one item per file.

Follow the `git-commit` skill (`.opencode/skill/git-commit/SKILL.md`) for the exact message format.

Workflow:

1. Confirm this is a git repository (`git rev-parse --git-dir`). Abort with a message if it is not.
2. Inspect the state with `git status --short` and `git diff` (plus `git diff --cached` if anything is already staged).
3. Stage all changes with `git add -A`. Gitignored files (e.g. `env.el`) are excluded automatically; report what actually got staged.
4. If nothing is staged, tell the user there is nothing to commit and stop.
5. Generate the commit message per the skill: a short subject line plus a bullet list describing the important changes, one bullet per file change.
6. Write the message to a temp file under the system temp directory and commit with `git commit -F <file>`. Do not add trailers (`Co-authored-by`, etc.) unless the user asks.
7. Report the commit hash and subject. Do not push unless the user explicitly asks.
