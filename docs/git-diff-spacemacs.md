# Checking Git Diffs in Spacemacs

Spacemacs uses [magit](https://magit.vc/) for git, wired in by the `git` layer, and
adds in-file diff markers via the `version-control` layer. This guide covers the
main ways to view a diff and how to move around the diff buffer.

Prerequisites: the `version-control` and `git` layers are enabled and you are
editing a file inside a git repository.

## Enable the layers

The default `~/.spacemacs` template already lists both layers. If they are
missing, add them to `dotspacemacs-configuration-layers`:

```lisp
(setq-default dotspacemacs-configuration-layers
              '(version-control
                git))
```

After changing layers, restart Spacemacs with `SPC q r`.

## View the diff of the current file

With point in a tracked file, press `SPC g f d` (bound to `magit-diff`). A diff
buffer opens showing the file's changes against HEAD, including staged and
unstaged modifications.

In the diff buffer:

| Key binding | Description              |
|-------------|--------------------------|
| `j` / `k`   | Move between hunks       |
| `+` / `=`   | Widen / narrow context   |
| `q`         | Close the diff window    |

## View all changes: magit status

`SPC g s` opens the **status buffer**, the hub for reviewing everything in the
working tree:

| Key binding | Description                                |
|-------------|--------------------------------------------|
| `TAB`       | On a file: expand / collapse its diff      |
| `s` / `u`   | Stage / unstage the file or hunk under point |
| `d`         | Open the diff popup to pick a range        |
| `j` / `k`   | Move between sections                      |
| `gr`        | Refresh                                    |

## Diff a range, branch, or commit

`SPC g m` opens the central magit dispatch menu. Press `d` inside it to open the
Diff popup, where you can diff against `HEAD`, the working tree, a specific
revision, or an arbitrary range.

## Spot changes without leaving your file

The `version-control` layer highlights changed lines with diff markers in the
fringe (or margin on TTY):

- `SPC g .` enters a transient state for hunks: `n` / `p` move to the next /
  previous hunk, `h` shows the hunk diff, `s` / `r` stage or revert the hunk.
- `SPC g v =` opens the hunk under point in a diff buffer.

## Navigate a diff buffer

Diff buffers run `diff-mode`. With the major-mode leader key (`SPC m` or `, m` in
spacemacs editing style, or `` ` ``):

| Key binding  | Description                          |
|--------------|--------------------------------------|
| `SPC m j`    | Next hunk                            |
| `SPC m k`    | Previous hunk                        |
| `SPC m g`    | Jump to the corresponding source line |
| `SPC m a`    | Apply the hunk at point              |
| `SPC m r`    | Revert the hunk at point             |
| `SPC m d`    | Kill the hunk at point               |
| `SPC m q`    | Close the diff window                |

## Optional configuration

Make the status buffer open fullscreen:

```elisp
(defun dotspacemacs/user-init ()
  (setq-default git-magit-status-fullscreen t))
```

Use [delta](https://github.com/dandavison/delta) syntax highlighting in diffs
(requires the `delta` binary installed):

```lisp
(setq-default dotspacemacs-configuration-layers
              '((git :variables git-enable-magit-delta-plugin t)))
```

## Verify it works

1. Open a file inside a git repository and edit it.
2. Press `SPC g f d` — a diff buffer shows your change.
3. Press `SPC m r` in that buffer to revert the hunk; the change disappears from
   the file.

## Troubleshooting

- **`SPC g` prefix does nothing** — the `git` layer is not enabled. Add it to
  `dotspacemacs-configuration-layers` and restart.
- **Diff is empty** — the file is untracked (newly created). Stage it first from
  the status buffer (`SPC g s`, then `s` on the file).
- **`SPC g f d` differs from old tutorials** — older Spacemacs used a `SPC g d`
  prefix (e.g. `SPC g d d`). The current binding lives under `SPC g f d`.
- **No diff markers in the margin** — markers appear after saving, or the layer
  variable `version-control-margin` may be set to `nil`.

## References

- [Git layer README](https://github.com/syl20bnr/spacemacs/blob/develop/layers/+source-control/git/README.org)
- [Version-control layer README](https://github.com/syl20bnr/spacemacs/blob/develop/layers/+source-control/version-control/README.org)
- [Magit manual](https://magit.vc/manual/magit/)
- [Practicalli Spacemacs: source control](https://practical.li/spacemacs/source-control/)
