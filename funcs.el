;;; funcs.el --- my-config layer functions File for Spacemacs  -*- lexical-binding: t; -*-

;; Define your custom functions here. They are loaded before the layer's
;; packages are configured, so they can be referenced by `keybindings.el'
;; and `packages.el'.
;;
;; Debugging helpers: `my-config/debug-*' functions capture the state of
;; Spacemacs/Emacs (messages, warnings, theme, layers) so issues can be
;; diagnosed without losing the offending output. Invoke them interactively
;; (M-x my-config/debug-...) or from `dotspacemacs/user-config'.

(defconst my-config/layer-dir
  (file-name-directory (or load-file-name default-directory))
  "Root of the my-config layer (this repository).")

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

(defun my-config/copy-messages-to-file (&optional file)
  "Write the *Messages* buffer to FILE and return the path written.

FILE defaults to `messages.log' in `my-config/debug-log-dir', creating
the directory if needed."
  (interactive)
  (let ((buffer (get-buffer "*Messages*")))
    (unless buffer
      (user-error "No *Messages* buffer"))
    (let ((path (expand-file-name (or file "messages.log")
                                  my-config/debug-log-dir)))
      (make-directory (file-name-directory path) t)
      (with-temp-file path
        (insert (with-current-buffer buffer (buffer-string))))
      (message "Messages copied to %s" path)
      path)))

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

;; --- Elisp complexity ---

(defun my-config/elisp-max-depth (&optional start end)
  "Return the maximum paren nesting depth in the region START..END.

START and END default to the whole buffer. The return value is a cons
\(MAX-DEPTH . POSITION) where POSITION is the buffer position of the
first point at which MAX-DEPTH is reached, or nil if the region contains
no parentheses.

Parentheses inside strings, comments and character literals are ignored
because the scan uses `parse-partial-sexp'."
  (let* ((start (or start (point-min)))
         (end (or end (point-max)))
         (max-depth 0)
         (max-pos nil))
    (save-excursion
      (save-restriction
        (widen)
        (goto-char start)
        (let ((state (syntax-ppss start)))
          (setq max-depth (nth 0 state))
          (when (> max-depth 0)
            (setq max-pos start))
          (while (< (point) end)
            (let ((next (parse-partial-sexp (point) end (1+ max-depth) nil state)))
              (setq state next)
              (when (> (nth 0 next) max-depth)
                (setq max-depth (nth 0 next)
                      max-pos (point))))))))
    (if (null max-pos)
        (cons 0 nil)
      (cons max-depth max-pos))))

(defun my-config/elisp-complexity ()
  "Measure the paren nesting depth of the current buffer or region.

If a region is active, only that region is measured. The result is shown
in a read-only *my-config complexity* buffer."
  (interactive)
  (let* ((use-region (use-region-p))
         (start (and use-region (region-beginning)))
         (end (and use-region (region-end)))
         (result (my-config/elisp-max-depth start end))
         (depth (car result))
         (pos (cdr result))
         (what (if use-region
                   (format "region %d..%d of buffer %s"
                           start end (buffer-name))
                 (format "buffer %s" (buffer-name)))))
    (with-current-buffer (get-buffer-create "*my-config complexity*")
      (let ((buffer-read-only nil))
        (erase-buffer)
        (insert (format "Elisp nesting-depth analysis\n")
                (format "Analyzed: %s\n" what)
                (format "Max paren nesting depth: %d\n" depth))
        (if pos
            (insert (format "First reached at line %d, position %d\n"
                            (line-number-at-pos pos) pos))
          (insert "No parentheses found\n"))
        (special-mode)))
    (pop-to-buffer "*my-config complexity*")
    (message "Max nesting depth: %d" depth)))
