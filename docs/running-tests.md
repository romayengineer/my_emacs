# Running the my-config Tests

The `my-config` Spacemacs layer has an ERT test suite in `tests/my-config-test.el`
covering the layer's `config.el`, `layers.el`, `packages.el`, the `opencode-tui`
theme, and the `my-config/debug-*` helpers. Tests run with the built-in ERT
framework and need no Spacemacs installed — they load the layer files under
`emacs -Q`.

Prerequisites: GNU Emacs with ERT (bundled since Emacs 24) and the layer
checked out at `~/.emacs.d/private/my-config` (or anywhere else).

## Run from the command line

From the layer directory (the repo root, or `~/.emacs.d/private/my-config`):

```sh
emacs -Q --batch -L . -l tests/my-config-test.el -f ert-run-tests-batch-and-exit
```

- `-L .` adds the layer directory to the load path.
- `-l tests/my-config-test.el` loads the suite.
- `-f ert-run-tests-batch-and-exit` runs every test and prints a summary.

A passing run ends with:

```
Ran 12 tests, 12 results as expected, 0 unexpected
```

Failures are listed individually with a backtrace and the failed assertion.
The command exits `0` when all tests pass and `1` if any fail, so it can be
used in a CI script or a pre-commit hook.

## Run from inside Emacs

### With the layer's command (recommended)

Restart Spacemacs (`SPC q r`) so the updated `funcs.el` is loaded, then:

- `M-x my-config/ert-run`

This loads the test file, runs every test, and opens the `*ert*` results buffer.
The summary line — e.g. `Ran 12 tests, 12 results were as expected` — sits at
the top of the buffer. The real Spacemacs function that the tests stub is
restored automatically after the run.

### With plain ERT

`M-x ert` only knows about tests that are already loaded, so load the suite
first:

1. `M-x load-file` and open `~/.emacs.d/private/my-config/tests/my-config-test.el`.
2. `M-x ert`, type `t` for all tests (or a selector), and press `RET`.

In the `*ert*` buffer:

| Key | Action                                |
|-----+---------------------------------------|
| `RET` | Show the details/backtrace of the test at point |
| `d` | Show the diff of a failed assertion    |
| `q` | Quit the `*ert*` buffer                |

Run a single test by using its name as the selector, e.g. `M-x ert` then
`my-config/layers-el-env-disables-git`. With point inside a test definition,
`C-u M-x ert` runs just that test.

## Verify it works

1. Run the batch command above and confirm the summary reports all tests as
   expected with 0 unexpected results.
2. Inside Emacs, run `M-x my-config/ert-run` and confirm the `*ert*` buffer
   reports the same counts.
3. Break something on purpose (e.g. set `my-config-enable-wheel` to `nil` in
   a scratch copy of `config.el`) and confirm the suite reports a failure —
   then revert the change.

## Troubleshooting

- **`M-x ert` says "No tests defined"** — the suite was not loaded. Run
  `M-x load-file` on `tests/my-config-test.el` first, or use
  `M-x my-config/ert-run`.
- **`my-config/ert-run` is not found** — the layer's `funcs.el` is stale in
  the running session; restart Emacs with `SPC q r`.
- **`Wrong number of arguments` from `ert-run-tests`** — use the batch entry
  point (`ert-run-tests-batch-and-exit`) or the interactive entry point
  (`ert-run-tests-interactively`); `ert-run-tests` itself requires two
  arguments in this Emacs build.
- **Tests pass on the command line but fail in the GUI session** — the
  running Emacs may have stale byte-compiled layer files; byte-compile with
  `emacs -Q --batch -f batch-byte-compile <file>.el` and restart.

## References

- [ERT manual (GNU Emacs)](https://www.gnu.org/software/emacs/manual/html_node/ert/)
- [GNU Emacs manual: Testing](https://www.gnu.org/software/emacs/manual/html_node/emacs/Testing.html)
- [Spacemacs testing conventions](https://github.com/syl20bnr/spacemacs/blob/develop/CONTRIBUTING.org)
