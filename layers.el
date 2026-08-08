;;; layers.el --- my-config layer dependencies File for Spacemacs  -*- lexical-binding: t; -*-
;;
;; Declares additional layers the my-config layer depends on.
;;
;; The `git' layer (magit) and the `lsp' layer (lsp-mode) are enabled by
;; default. Disable either by setting `my-config-enable-git' or
;; `my-config-enable-lsp' to nil in the gitignored `env.el'.

(defvar my-config-enable-git t
  "If non-nil, declare the `git' layer (magit support).")

(defvar my-config-enable-lsp t
  "If non-nil, declare the `lsp' layer (lsp-mode support).")

;; Load personal overrides from `env.el' (gitignored) before deciding
;; which layers to declare.
(let* ((layer-dir (or (and load-file-name
                           (file-name-directory load-file-name))
                      default-directory))
       (env-file (expand-file-name "env.el" layer-dir)))
  (when (file-exists-p env-file)
    (load env-file nil t)))

(when my-config-enable-git
  (configuration-layer/declare-layer-dependencies '(git)))

(when my-config-enable-lsp
  (configuration-layer/declare-layer-dependencies '(lsp)))
