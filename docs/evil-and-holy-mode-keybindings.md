# Evil and Holy (Emacs) Mode Keybindings

Spacemacs ships with three editing styles: **Vim** (evil, the default), **Emacs**
("holy mode"), and **Hybrid**. This guide compares the key combinations for
common tasks — searching, switching buffers, and window management — in evil
and holy mode.

Prerequisites: a working Spacemacs installation. All Spacemacs leader-key
bindings work identically in both styles; the only real differences are the
leader key itself and the plain text-navigation keys.

## The leader key

The Spacemacs leader key opens a mnemonic menu (`b` for buffer, `f` for file,
`s` for search, `w` for windows). It is the single most important binding to know:

| Editing style | Leader key | Example: switch buffer |
|---------------|------------|------------------------|
| Evil (vim)    | `SPC`      | `SPC b b`              |
| Holy (emacs)  | `M-m`      | `M-m b b`              |

Every `SPC ...` binding has a `M-m ...` twin in holy mode, so once you learn the
`SPC` prefixes you can use the same menu in either style.

You can switch between styles on the fly — useful for pair programming:

- `SPC t E e` — toggle holy (emacs) style on/off (from holy mode: `M-m t E e`)
- `SPC t E h` — toggle hybrid style on/off

To make holy mode the default, set `dotspacemacs-editing-style` to `emacs` in
`~/.spacemacs`:

```lisp
(setq-default dotspacemacs-editing-style 'emacs)
```

Restart with `SPC q r` (or resynchronize with `SPC f e R`) after editing the
dotfile.

## Search text

### Quick search in the current file

| Task                      | Evil mode                          | Holy mode                       |
|---------------------------|------------------------------------|---------------------------------|
| Search forward            | `/`                                | `C-s`                           |
| Search backward           | `?`                                | `C-r`                           |
| Next / previous match     | `n` / `N`                          | `C-s` / `C-r` again             |
| Search word under cursor  | `*` (forward) / `#` (backward)     | `M-m s s` with the symbol       |
| Clear result highlighting | `SPC s c` or `:noh`                | `M-m s c`                       |

In holy mode `C-s` starts an incremental search (`isearch`); keep typing to
extend the pattern and press `C-g` to abort. In evil mode `/` behaves like Vim's
search, but *note:* the pattern still uses Emacs regular-expression syntax, so
`(`, `)`, `|`, `{`, `}` must be escaped with backslashes (e.g. `\|`).

### Spacemacs search (works in both styles)

For anything beyond quick in-buffer search, use the `s` prefix with a **tool**
(`a`=ag, `g`=grep, `k`=ack, `r`=rg) and a **scope**; omitting the tool picks the
first one installed (rg, then ag, ack, grep):

| Key binding              | Scope                         |
|--------------------------|-------------------------------|
| `SPC s s` / `M-m s s`    | Search in the current file    |
| `SPC s b` / `M-m s b`    | Search in all open buffers    |
| `SPC s p` / `M-m s p`    | Search in the current project |
| `SPC s d` / `M-m s d`    | Search in the current directory |
| `SPC s c` / `M-m s c`    | Clear search highlighting     |

Using an uppercase scope key uses the symbol under point (or the active
selection) as the search input, e.g. `SPC s P` searches the project for the
symbol under the cursor.

## Move between buffers

| Task                       | Evil mode                 | Holy mode                  |
|----------------------------|---------------------------|----------------------------|
| Switch to a buffer         | `SPC b b`                 | `M-m b b` or `C-x b`       |
| Next buffer                | `SPC b n`                 | `M-m b n`                  |
| Previous buffer            | `SPC b p`                 | `M-m b p`                  |
| Switch to alternate buffer | `SPC TAB`                 | `M-m TAB`                  |
| Kill the current buffer    | `SPC b d` or `:bdelete`   | `M-m b d` or `C-x k`       |
| Reopen last killed buffer  | `SPC b u`                 | `M-m b u`                  |

Vim-style ex commands work in evil mode too: `:bnext`, `:bprevious`, `:bdelete`.
The `SPC b .` / `M-m b .` transient state lets you cycle buffers with single
keys (`n`, `p`, `d`) without repeating the leader key.

## Manage windows

| Task                        | Evil mode            | Holy mode         |
|-----------------------------|----------------------|-------------------|
| Cycle between windows       | `SPC w w`            | `M-m w w`         |
| Move to window left/down/up/right | `SPC w h` / `j` / `k` / `l` | `M-m w h` / `j` / `k` / `l` |
| Vertical split              | `SPC w v`            | `M-m w v`         |
| Horizontal split            | `SPC w s`            | `M-m w s`         |
| Delete the current window   | `SPC w d`            | `M-m w d`         |
| Undo a closed window        | `SPC w u`            | `M-m w u`         |
| Go to window by number      | `SPC 1` … `SPC 9`    | `M-m 1` … `M-m 9` |

Every window shows a number at the start of the mode-line; `SPC 0` selects
sidebar windows (e.g. treemacs).

## Files and common tasks

| Task                  | Evil mode                 | Holy mode              |
|-----------------------|---------------------------|------------------------|
| Find file             | `SPC f f`                 | `M-m f f` or `C-x C-f` |
| Recent files          | `SPC f r`                 | `M-m f r`              |
| Save file             | `SPC f s` or `:w`         | `M-m f s` or `C-x C-s` |
| Save all open buffers | `SPC f S`                 | `M-m f S`              |
| Run a command (M-x)   | `SPC SPC`                 | `M-m SPC` or `M-x`     |
| Describe a key        | `SPC h d k`               | `M-m h d k`            |

## Verify it works

1. In evil mode press `/`, type a word from the buffer, then `n` — point jumps to
   the next match.
2. Press `SPC t E e` to switch to holy mode. `C-s` then re-searches the same word
   incrementally; press `C-g` to cancel.
3. Press `M-m b b` to see the buffer list; select a buffer to switch to it.
4. Open two files, then `SPC w v` (evil) or `M-m w v` (holy) to split the window,
   and `SPC w w` / `M-m w w` to jump between the two windows.

## Troubleshooting

- **`M-m` does nothing** — you are in vim style. Toggle with `SPC t E e`, or set
  `dotspacemacs-editing-style` to `emacs` in the dotfile and restart.
- **`C-s` appears to freeze Emacs in a terminal** — this is the terminal's XON
  flow control. Run `stty -ixon` in your shell, or use `M-m s s` instead.
- **`/` search behaves unexpectedly** — the pattern is Emacs regex, not Vim
  regex. Escape `(`, `)`, `|`, `{`, `}` with backslashes.
- **`SPC s ...` uses a different tool than expected** — the default search tool
  is the first one found in `dotspacemacs-search-tools` (order: rg, ag, ack,
  grep). Install `rg` for the fastest project search.

## References

- [Spacemacs documentation](https://github.com/syl20bnr/spacemacs/blob/develop/doc/DOCUMENTATION.org) — editing styles, search, buffers, windows
- [Migrating from Vim (VIMUSERS.org)](https://github.com/syl20bnr/spacemacs/blob/develop/doc/VIMUSERS.org)
- [Emacs manual: Search](https://www.gnu.org/software/emacs/manual/emacs.html#Search)
