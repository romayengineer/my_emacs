---
name: git-commit
description: Create a git commit message that is a bullet list of the important changes, one item per file. Use when the user runs /git-commit or asks to "commit", "make a commit", or "create a git commit".
---

# git-commit

Writes commit messages as a bullet list of the important changes, one item per file change.

## Message format

A short imperative subject line, a blank line, then a bullet list. Each bullet names the file and describes what changed:

```
Update my-config layer

- config.el: enable mouse wheel scrolling, controlled by my-config-enable-wheel
- layers.el: declare the git layer (magit) by default
- .gitignore: ignore env.el
```

## Rules

- Prefix each bullet with the file path (relative to the repo root) followed by a colon.
- One bullet per important change. If a file has several unrelated important changes, use one bullet per change (repeating the filename).
- Use imperative tense ("add", "fix", "enable", "move"). Keep bullets concise.
- Include only important changes. Skip trivial edits (whitespace, formatting-only churn) unless they are the point of the commit.
- Describe renames/moves as such in a single bullet.
- Base bullets strictly on the actual diff from `git status` / `git diff`. Never invent changes.
- The subject summarizes the overall change; the per-file details live in the body bullets.
