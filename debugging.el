;;; debug.el --- my-config layer debugging helpers -*- lexical-binding: t; -*-
;;
;; Loaded by `funcs.el'. These functions capture the state of
;; Spacemacs/Emacs (messages, warnings, theme, layers) so issues can be
;; diagnosed without losing the offending output. Invoke them
;; interactively (M-x my-config/debug-...) or from
;; `dotspacemacs/user-config'.

(defvar my-config/debug-log-dir
  (expand-file-name "my-config-debug/" temporary-file-directory)
  "Directory where `my-config/debug-*' output is written.")

(defun my-config/debug-timestamp ()
  "Return a timestamp string for log filenames."
  (format-time-string "%Y%m%d-%H%M%S"))

(defun my-config/debug-dump-buffers (&optional file)
  "Dump *Messages*, *Warnings* and the Spacemacs home buffer to FILE.

FILE defaults to `my-config/debug-log-dir'/messages-<timestamp>.log.
Return the path written."
  (interactive)
  (let* ((path (expand-file-name
                (or file (format "messages-%s.log" (my-config/debug-timestamp)))
                my-config/debug-log-dir)))
    (make-directory my-config/debug-log-dir t)
    (with-temp-file path
      (dolist (spec '(("*Messages*" . "*Messages*")
                      ("*Warnings*" . "*Warnings*")
                      ("*spacemacs*" . "Spacemacs home buffer")))
        (insert (format "\n===== %s (%s) =====\n" (cdr spec) (car spec)))
        (if (get-buffer (car spec))
            (insert (with-current-buffer (car spec) (buffer-string)))
          (insert "(not present)\n"))))
    (message "Debug log written to %s" path)
    path))

(defun my-config/dump-buffer-to-log (&optional buffer file)
  "Dump BUFFER's contents to a .log file and return the path written.

BUFFER defaults to the current buffer. The filename is derived from the
buffer name (unsafe characters stripped) plus `.log', e.g. *Messages*
becomes Messages.log. FILE, if given, overrides that filename. The file
is written to `my-config/debug-log-dir', creating the directory if
needed."
  (interactive)
  (let* ((buffer (or buffer (current-buffer)))
         (name (buffer-name buffer))
         (safe-name (replace-regexp-in-string "[^A-Za-z0-9._-]+" "" name))
         (safe-name (if (string-empty-p safe-name) "buffer" safe-name))
         (path (expand-file-name (or file (concat safe-name ".log"))
                                 my-config/debug-log-dir)))
    (make-directory my-config/debug-log-dir t)
    (with-temp-file path
      (insert (with-current-buffer buffer (buffer-string))))
    (message "Dumped buffer %s to %s" name path)
    path))

(defun my-config/copy-messages-to-file (&optional file)
  "Write the *Messages* buffer to FILE and return the path written.

FILE defaults to `Messages.log' in `my-config/debug-log-dir' (derived
from the buffer name), creating the directory if needed."
  (interactive)
  (let ((buffer (get-buffer "*Messages*")))
    (unless buffer
      (user-error "No *Messages* buffer"))
    (my-config/dump-buffer-to-log buffer file)))

(defun my-config/debug-grep-warnings (&optional buffer)
  "Show lines mentioning warnings or errors in BUFFER.
BUFFER defaults to the *Messages* and *Warnings* buffers and may be a
single buffer name or a list of them."
  (interactive)
  (let* ((buffers (or buffer '("*Messages*" "*Warnings*")))
         (buffers (if (listp buffers) buffers (list buffers)))
         (hits '()))
    (dolist (bname buffers)
      (when (get-buffer bname)
        (with-current-buffer bname
          (goto-char (point-min))
          (while (re-search-forward
                  ".*\\(?:[Ww]arning\\|[Ee]rror\\|Unknown\\|void-\\|invalid\\|failed\\|Failed\\)[^\n]*"
                  nil t)
            (push (format "%s: %s" bname (string-trim (match-string 0))) hits)))))
    (if hits
        (let ((hits (nreverse hits)))
          (message "Found %d hits:\n%s"
                   (length hits) (mapconcat #'identity hits "\n"))
          hits)
      (message "No warning/error lines found in %s."
               (mapconcat #'identity buffers ", "))
      nil)))

(defun my-config/debug-report ()
  "Print and return a summary of the runtime environment for debugging."
  (interactive)
  (let ((report
         (mapconcat
            #'identity
            (list
             (format "Emacs: %s (%s)" emacs-version system-type)
             (format "Spacemacs version: %S"
                     (and (boundp 'spacemacs-version) spacemacs-version))
             (format "my-config env: git=%S wheel=%S font=%S"
                     (and (boundp 'my-config-enable-git) my-config-enable-git)
                     (and (boundp 'my-config-enable-wheel) my-config-enable-wheel)
                     (and (boundp 'my-config-font-size) my-config-font-size))
             (format "Active theme: %S (delayed: %S, fallback: %S)"
                     (and (boundp 'spacemacs--cur-theme) spacemacs--cur-theme)
                     (and (boundp 'spacemacs--delayed-user-theme)
                          spacemacs--delayed-user-theme)
                     (and (boundp 'spacemacs--fallback-theme)
                          spacemacs--fallback-theme))
             (format "opencode-tui loadable: %S"
                     (memq 'opencode-tui (custom-available-themes)))
             (format "Config error count: %S"
                     (and (boundp 'configuration-layer-error-count)
                          configuration-layer-error-count))
             (format "Used layers (%d): %S"
                     (length (and (boundp 'configuration-layer--used-layers)
                                  configuration-layer--used-layers))
                     (and (boundp 'configuration-layer--used-layers)
                          configuration-layer--used-layers))
             (format "opencode-tui theme package dir: %S"
                     (if (fboundp 'spacemacs//get-theme-package-directory)
                         (spacemacs//get-theme-package-directory 'opencode-tui)
                       "n/a")))
            "\n")))
    (message "%s" report)
    report))

(defun my-config/debug-on ()
  "Enable `debug-on-error' and unbounded message logging for debugging."
  (interactive)
  (toggle-debug-on-error)
  (setq message-log-max t)
  (message "debug-on-error=%S message-log-max=%S"
           debug-on-error message-log-max))

;;; debug.el ends here
