;;; complexity.el --- my-config layer elisp complexity tool -*- lexical-binding: t; -*-
;;
;; Loaded by `funcs.el'. Measures paren nesting depth of Emacs Lisp as a
;; simple complexity heuristic.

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

;;; complexity.el ends here
