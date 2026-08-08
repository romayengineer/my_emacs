;;; config.el --- my-config layer configuration File for Spacemacs  -*- lexical-binding: t; -*-

;; Layer variables. Set them in `dotspacemacs-configuration-layers' or in
;; `dotspacemacs/user-init', e.g.:
;;   (my-config :variables my-config-font-size 140)
;; For machine-specific values, prefer the gitignored `env.el' file.

(defvar my-config-font-size 120
  "Default font size (in 1/10 pt) used by this layer.")

(defvar my-config-enable-wheel t
  "If non-nil, enable mouse wheel (wheel-up / wheel-down) scrolling.")

;; Load personal overrides from `env.el' (gitignored) if it exists.
(let ((env-file (expand-file-name "env.el"
                                  (file-name-directory load-file-name))))
  (when (file-exists-p env-file)
    (load env-file nil t)))

;; General configuration goes here. It is evaluated when the layer is
;; loaded, before packages are configured.
;; Example:
;; (setq-default tab-width 4)
;; (add-hook 'prog-mode-hook #'display-line-numbers-mode)

;; --- Mouse wheel ---
;; Enable wheel-up / wheel-down scrolling with a predictable amount:
;; one line per wheel step (shift = 5 lines, control = whole page).
;; Disable by setting `my-config-enable-wheel' to nil in `env.el'.
(require 'mwheel)
(when my-config-enable-wheel
  (mouse-wheel-mode 1)
  (setq mouse-wheel-scroll-amount '(1 ((shift) . 5) ((control) . nil)))
  (setq mouse-wheel-progressive-speed nil)
  (when (boundp 'mouse-wheel-follow-mouse)
    (setq mouse-wheel-follow-mouse t)))
