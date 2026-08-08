;;; funcs.el --- my-config layer functions File for Spacemacs  -*- lexical-binding: t; -*-

;; This file is the entry point for the layer's function modules. It
;; defines `my-config/layer-dir' and loads the cohesive module files:
;;   - debugging.el  : my-config/debug-* diagnostics helpers
;;   - testing.el    : my-config/ert-run test runner
;;   - complexity.el : my-config/elisp-* nesting-depth tool
;;
;; Spacemacs loads `funcs.el' at layer configuration time, which pulls in
;; all modules above.

(defconst my-config/layer-dir
  (file-name-directory (or load-file-name default-directory))
  "Root of the my-config layer (this repository).")

(load (expand-file-name "debugging.el" my-config/layer-dir))
(load (expand-file-name "testing.el" my-config/layer-dir))
(load (expand-file-name "complexity.el" my-config/layer-dir))

;;; funcs.el ends here
