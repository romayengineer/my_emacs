;;; packages.el --- my-config layer packages File for Spacemacs  -*- lexical-binding: nil; -*-
;;
;; This layer holds personal configuration. It is loaded from
;; ~/.emacs.d/private/my-config (see README.org for installation).

(defconst my-config-packages
  '((opencode-tui-theme :location local))
  "List of packages for the my-config layer.")

(defun my-config/init-opencode-tui-theme ()
  "Register the `opencode-tui' theme on `custom-theme-load-path'.

`load-file-name' is bound to the layer's `packages.el' when Spacemacs
runs init functions. Spacemacs also adds theme package directories to
`custom-theme-load-path' automatically, so this is only a safeguard."
  (when load-file-name
    (let ((dir (expand-file-name "local/opencode-tui-theme"
                                 (file-name-directory load-file-name))))
      (when (file-directory-p dir)
        (add-to-list 'custom-theme-load-path dir)))))
