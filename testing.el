;;; testing.el --- my-config layer test runner -*- lexical-binding: t; -*-
;;
;; Loaded by `funcs.el'. Provides a single command to run the layer's
;; ERT test suite from inside Spacemacs.

;; `my-config/layer-dir' is defined in `funcs.el'.
(defvar my-config/layer-dir)

(defun my-config/ert-run ()
  "Run the my-config ERT test suite and show results in the *ert* buffer.

Loads `tests/my-config-test.el' from the layer, then runs every test
with selector `t'. The *ert* buffer shows the pass/fail summary, e.g.
\"Ran 12 tests, 12 results as expected, 0 unexpected\".

The test file stubs `configuration-layer/declare-layer-dependencies'
for the duration of the run; the original definition is restored
afterwards."
  (interactive)
  (require 'ert)
  (let ((test-file (expand-file-name "tests/my-config-test.el"
                                     my-config/layer-dir))
        (real-declare (and (fboundp 'configuration-layer/declare-layer-dependencies)
                           (symbol-function
                            'configuration-layer/declare-layer-dependencies))))
    (unless (file-exists-p test-file)
      (user-error "Test file not found: %s" test-file))
    (unwind-protect
        (progn
          (load test-file nil t)
          (ert-run-tests-interactively t))
      (if real-declare
          (fset 'configuration-layer/declare-layer-dependencies real-declare)
        (fmakunbound 'configuration-layer/declare-layer-dependencies)))))

;;; testing.el ends here
