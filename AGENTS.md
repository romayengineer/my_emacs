# AGENTS.md

## Purpose

This repo is a **Spacemacs configuration layer** named `my-config` plus
documentation for GNU Emacs / Spacemacs. The repo root IS the layer:
`config.el`, `layers.el`, `funcs.el`, `keybindings.el`, `packages.el` are
loaded by Spacemacs; `layers.el` declares the `git`/`lsp` layers via
`my-config-enable-git`/`my-config-enable-lsp`. `funcs.el` is an
aggregator that loads `debugging.el`, `testing.el`, and `complexity.el`.
`local/` holds local packages (the `opencode-tui` theme).

## Scope rules

- Emacs Lisp here must be valid Spacemacs layer code (layer variables,
  `defun <layer>/<func>`, `spacemacs/set-leader-keys`).
- Docs must stay accurate against the current Spacemacs develop branch and
  the Emacs release it targets; Spacemacs conventions (`SPC` leader key,
  `dotspacemacs-*` variables) change — verify before writing.
- The `opencode-tui` theme ports the opencode TUI palette; if that palette
  changes upstream, update `local/opencode-tui-theme/opencode-tui-theme.el`.

## Install / layout

- Installed at `~/.emacs.d/private/my-config` (symlink to this repo) and
  enabled via `my-config` in `dotspacemacs-configuration-layers`.
- Theme package: `(opencode-tui-theme :location local)` declared in
  `packages.el`; `opencode-tui` is first in `dotspacemacs-themes`.
- See `README.org` for the full install/update instructions.

## State

- Git repo on `main`, remote `origin` = `git@github.com:romayengineer/my_emacs.git`.
- Tests use the built-in ERT framework in `tests/my-config-test.el`. Run with:
  `emacs -Q --batch -L <repo-root> -l tests/my-config-test.el -f ert-run-tests-batch-and-exit`
  Tests run under `emacs -Q` (no Spacemacs); the one Spacemacs API the layer
  uses is stubbed in the test file.
- To sanity-check an `.el` change, byte-compile with:
  `emacs -Q --batch -f batch-byte-compile <file>.el`
- If tooling is ever added (e.g. an Org/Markdown linter), record the exact
  commands here.
