;;; my-config-test.el --- ERT tests for the my-config layer  -*- lexical-binding: t; -*-

;; Run with:
;;   emacs -Q --batch -L <repo-root> -l tests/my-config-test.el \
;;     -f ert-run-tests-batch-and-exit
;;
;; The tests load the layer files under `emacs -Q' (no Spacemacs), so any
;; Spacemacs API used by the layer is stubbed here.

(require 'ert)
(require 'cl-lib)

;;; --- Paths ---

(defconst my-config-test-dir
  (file-name-directory (or load-file-name buffer-file-name
                           default-directory))
  "Directory containing this test file.")

(defconst my-config-test-layer-dir
  (expand-file-name ".." my-config-test-dir)
  "Repository root, which is also the layer directory.")

;;; --- Spacemacs API stubs ---

(defvar my-config-test-declared-layers nil
  "Accumulated layers passed to the stubbed `declare-layer-dependencies'.")

(defun configuration-layer/declare-layer-dependencies (layer-names)
  "Stub for the Spacemacs API used by `layers.el'."
  (dolist (l layer-names)
    (cl-pushnew l my-config-test-declared-layers)))

;;; --- Test helpers ---

(defun my-config-test/reset-layer-vars ()
  "Unbind layer variables and reset global state between tests."
  (dolist (v '(my-config-font-size my-config-enable-wheel
               my-config-enable-git my-config-enable-lsp))
    (when (boundp v) (makunbound v)))
  (when (boundp 'mouse-wheel-mode)
    (mouse-wheel-mode -1))
  (setq my-config-test-declared-layers nil))

(defun my-config-test/make-scenario (env-alist)
  "Create a temp dir with copies of `config.el' and `layers.el'.

ENV-ALIST is a list of (VARIABLE . VALUE) pairs written to an `env.el'
in the scenario dir, or nil for a dir without `env.el'. Return the dir."
  (let ((dir (make-temp-file "my-config-test-" t)))
    (copy-file (expand-file-name "config.el" my-config-test-layer-dir)
               (expand-file-name "config.el" dir))
    (copy-file (expand-file-name "layers.el" my-config-test-layer-dir)
               (expand-file-name "layers.el" dir))
    (when env-alist
      (with-temp-file (expand-file-name "env.el" dir)
        (dolist (pair env-alist)
          (insert (format "(setq %S %S)\n" (car pair) (cdr pair))))))
    dir))

(defun my-config-test/load-config (dir)
  "Load `config.el' from DIR."
  (load (expand-file-name "config.el" dir) nil t))

(defun my-config-test/load-layers (dir)
  "Load `layers.el' from DIR."
  (load (expand-file-name "layers.el" dir) nil t))

;;; --- config.el ---

(ert-deftest my-config/config-el-defaults-without-env ()
  "Without an `env.el', config.el applies its defaults."
  (let ((dir (my-config-test/make-scenario nil)))
    (unwind-protect
        (progn
          (my-config-test/reset-layer-vars)
          (my-config-test/load-config dir)
          (should (eq my-config-font-size 120))
          (should my-config-enable-wheel)
          (should mouse-wheel-mode)
          (should (equal mouse-wheel-scroll-amount '(1 ((shift) . 5) ((control) . nil)))))
      (delete-directory dir t))))

(ert-deftest my-config/config-el-env-overrides ()
  "An `env.el' in the layer directory overrides the defaults."
  (let ((dir (my-config-test/make-scenario
              '((my-config-enable-wheel . nil)
                (my-config-font-size . 160)))))
    (unwind-protect
        (progn
          (my-config-test/reset-layer-vars)
          (my-config-test/load-config dir)
          (should (null my-config-enable-wheel))
          (should (eq my-config-font-size 160))
          (should (not mouse-wheel-mode)))
      (delete-directory dir t))))

;;; --- layers.el ---

(ert-deftest my-config/layers-el-declares-git-by-default ()
  "Without an `env.el', the git layer is declared."
  (let ((dir (my-config-test/make-scenario nil)))
    (unwind-protect
        (progn
          (my-config-test/reset-layer-vars)
          (my-config-test/load-layers dir)
          (should (member 'git my-config-test-declared-layers)))
      (delete-directory dir t))))

(ert-deftest my-config/layers-el-env-disables-git ()
  "`my-config-enable-git' nil in `env.el' skips the git layer."
  (let ((dir (my-config-test/make-scenario '((my-config-enable-git . nil)))))
    (unwind-protect
        (progn
          (my-config-test/reset-layer-vars)
          (my-config-test/load-layers dir)
          (should (not (member 'git my-config-test-declared-layers)))
          (should (member 'lsp my-config-test-declared-layers)))
      (delete-directory dir t))))

(ert-deftest my-config/layers-el-declares-lsp-by-default ()
  "Without an `env.el', the lsp layer is declared."
  (let ((dir (my-config-test/make-scenario nil)))
    (unwind-protect
        (progn
          (my-config-test/reset-layer-vars)
          (my-config-test/load-layers dir)
          (should (member 'lsp my-config-test-declared-layers)))
      (delete-directory dir t))))

(ert-deftest my-config/layers-el-env-disables-lsp ()
  "`my-config-enable-lsp' nil in `env.el' skips the lsp layer."
  (let ((dir (my-config-test/make-scenario '((my-config-enable-lsp . nil)))))
    (unwind-protect
        (progn
          (my-config-test/reset-layer-vars)
          (my-config-test/load-layers dir)
          (should (not (member 'lsp my-config-test-declared-layers)))
          (should (member 'git my-config-test-declared-layers)))
      (delete-directory dir t))))

;;; --- packages.el ---

(ert-deftest my-config/packages-declares-theme ()
  "The layer ships `opencode-tui-theme' as a local package."
  (load (expand-file-name "packages.el" my-config-test-layer-dir) nil t)
  (should (equal my-config-packages '((opencode-tui-theme :location local)))))

(ert-deftest my-config/init-theme-registers-load-path ()
  "The theme init function adds the theme dir to `custom-theme-load-path'."
  (load (expand-file-name "packages.el" my-config-test-layer-dir) nil t)
  (let ((load-file-name (expand-file-name "packages.el"
                                          my-config-test-layer-dir))
        (custom-theme-load-path nil))
    (my-config/init-opencode-tui-theme)
    (should (member (expand-file-name "local/opencode-tui-theme"
                                      my-config-test-layer-dir)
                    custom-theme-load-path))))

;;; --- opencode-tui-theme ---

(ert-deftest my-config/theme-self-registers-on-load ()
  "Loading the theme file adds its directory to `custom-theme-load-path'."
  (let ((custom-theme-load-path nil))
    (load (expand-file-name "local/opencode-tui-theme/opencode-tui-theme.el"
                            my-config-test-layer-dir)
          nil t)
    (should (member (file-name-as-directory
                     (expand-file-name "local/opencode-tui-theme"
                                       my-config-test-layer-dir))
                    custom-theme-load-path))))

(ert-deftest my-config/theme-loads ()
  "The opencode-tui theme can be loaded and enabled."
  (let ((custom-theme-load-path
         (list (expand-file-name "local/opencode-tui-theme"
                                 my-config-test-layer-dir)
               custom-theme-directory t)))
    (load-theme 'opencode-tui t)
    (should (memq 'opencode-tui custom-enabled-themes))
    (disable-theme 'opencode-tui)))

(ert-deftest my-config/theme-no-nil-face-attributes ()
  "The theme must not set face attributes to nil.

Emacs 29+ warns at runtime with `nil value is invalid, use
`unspecified' instead' for nil face attributes (observed for
trailing-whitespace and which-key-separator-face). Guard the theme
source against this regression."
  (let ((theme-file
         (expand-file-name "local/opencode-tui-theme/opencode-tui-theme.el"
                           my-config-test-layer-dir))
        (bad '()))
    (with-temp-buffer
      (insert-file-contents theme-file)
      (goto-char (point-min))
      (while (re-search-forward
              ":foreground nil\\|:background nil\\|:underline nil\\|:slant nil\\|:weight nil\\|:height nil"
              nil t)
        (push (string-trim
               (buffer-substring-no-properties (line-beginning-position)
                                               (line-end-position)))
              bad)))
    (should (null bad))))

;;; --- funcs.el (debug tooling) ---

(load (expand-file-name "funcs.el" my-config-test-layer-dir) nil t)

(ert-deftest my-config/debug-grep-warnings-finds-hits ()
  "`my-config/debug-grep-warnings' collects warning/error lines."
  (with-temp-buffer
    (insert "plain line\nWarning (x): something\nbar error line\n")
    (let ((hits (my-config/debug-grep-warnings (buffer-name))))
      (should (= 2 (length hits)))
      (should (string-match-p "Warning (x): something" (car hits))))))

(ert-deftest my-config/debug-grep-warnings-ignores-clean ()
  "`my-config/debug-grep-warnings' returns nil for a clean buffer."
  (with-temp-buffer
    (insert "just\nsome\nlines\n")
    (should (null (my-config/debug-grep-warnings (buffer-name))))))

(ert-deftest my-config/debug-dump-writes-file ()
  "`my-config/debug-dump-buffers' writes a log file."
  (let ((my-config/debug-log-dir (make-temp-file "my-config-test-debug-" t))
        (file "test.log"))
    (unwind-protect
        (let ((path (my-config/debug-dump-buffers file)))
          (should (file-exists-p path))
          (with-temp-buffer
            (insert-file-contents path)
            (should (string-match-p "\\*Messages\\*" (buffer-string)))))
      (delete-directory my-config/debug-log-dir t))))

(ert-deftest my-config/debug-report-returns-string ()
  "`my-config/debug-report' returns a report string with key fields."
  (let ((report (my-config/debug-report)))
    (should (stringp report))
    (should (string-match-p "Emacs:" report))
    (should (string-match-p "my-config env:" report))
    (should (string-match-p "Active theme:" report))))

(ert-deftest my-config/dump-buffer-to-log-writes-file ()
  "`my-config/dump-buffer-to-log' writes the buffer content to a .log file."
  (let ((my-config/debug-log-dir (make-temp-file "my-config-test-log-" t)))
    (unwind-protect
        (with-temp-buffer
          (insert "line one\nline two\n")
          (let ((path (my-config/dump-buffer-to-log (current-buffer))))
            (should (file-exists-p path))
            (should (string-suffix-p ".log" path))
            (with-temp-buffer
              (insert-file-contents path)
              (should (equal (buffer-string) "line one\nline two\n")))))
      (delete-directory my-config/debug-log-dir t))))

(ert-deftest my-config/dump-buffer-to-log-sanitizes-name ()
  "Unsafe buffer-name characters are stripped from the log filename."
  (let ((my-config/debug-log-dir (make-temp-file "my-config-test-log-" t)))
    (unwind-protect
        (with-temp-buffer
          (rename-buffer "*My * Buffer*")
          (let ((path (my-config/dump-buffer-to-log (current-buffer))))
            (should (file-exists-p path))
            (should (equal (file-name-nondirectory path) "MyBuffer.log"))))
      (delete-directory my-config/debug-log-dir t))))

(ert-deftest my-config/copy-messages-to-file-delegates ()
  "`my-config/copy-messages-to-file' dumps the *Messages* buffer."
  (let ((my-config/debug-log-dir (make-temp-file "my-config-test-log-" t)))
    (unwind-protect
        (with-current-buffer (get-buffer-create "*Messages*")
          (let ((buffer-read-only nil))
            (erase-buffer)
            (insert "msg one\nmsg two\n"))
          (let ((path (my-config/copy-messages-to-file)))
            (should (file-exists-p path))
            (should (equal (file-name-nondirectory path) "Messages.log"))
            (with-temp-buffer
              (insert-file-contents path)
              (should (equal (buffer-string) "msg one\nmsg two\n")))))
      (delete-directory my-config/debug-log-dir t))))

;;; --- Elisp complexity ---

(ert-deftest my-config/elisp-depth-simple ()
  "A simple defun has maximum nesting depth 2."
  (with-temp-buffer
    (emacs-lisp-mode)
    (insert "(defun f (x) (+ x 1))")
    (should (= (car (my-config/elisp-max-depth)) 2))))

(ert-deftest my-config/elisp-depth-nested ()
  "Deeply nested forms report the correct maximum depth."
  (with-temp-buffer
    (emacs-lisp-mode)
    (insert "(defun f (x) (if x (mapcar (lambda (y) (+ y 1)) xs) nil))")
    ;; defun=1 if=2 mapcar=3 lambda=4 (+)=5
    (should (= (car (my-config/elisp-max-depth)) 5))))

(ert-deftest my-config/elisp-depth-ignores-strings-comments-chars ()
  "Parens in strings, comments and char literals are not counted."
  (with-temp-buffer
    (emacs-lisp-mode)
    (insert "(defun f ()\n"
            "  ;(((((((\n"
            "  (concat \"((((((((((((((\")\n"
            "  (char-code ?\\()\n"
            "  (+ 1 2))")
    (should (= (car (my-config/elisp-max-depth)) 2))))

(ert-deftest my-config/elisp-depth-region ()
  "Only the given region is measured."
  (with-temp-buffer
    (emacs-lisp-mode)
    (insert "(a (b)) (c (d (e)))")
    (let ((start (save-excursion
                   (goto-char (point-min))
                   (search-forward "(c")
                   (match-beginning 0))))
      (should (= (car (my-config/elisp-max-depth start (point-max))) 3)))))

(ert-deftest my-config/elisp-depth-empty ()
  "An empty buffer has depth 0 and no position."
  (with-temp-buffer
    (emacs-lisp-mode)
    (should (equal (my-config/elisp-max-depth) '(0 . nil)))))

;;; my-config-test.el ends here
