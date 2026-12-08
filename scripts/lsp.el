(use-package glsl-mode
  :ensure t
  :mode ("\\.\\(glsl\\|vert\\|frag\\|comp\\|geom\\|tesc\\|tese\\)\\'")
  :hook (glsl-mode . eglot-ensure))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(glsl-mode . ("glsl_analyzer"))))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-ignored-server-capabilities
               :documentFormattingProvider)
  (add-to-list 'eglot-ignored-server-capabilities
               :documentRangeFormattingProvider)
  (add-to-list 'eglot-ignored-server-capabilities
               :documentOnTypeFormattingProvider))

;; =========================================================
;; 1. Eglot Core & Bindings
;; =========================================================
(use-package eglot
  :ensure nil
  :bind
  (:map eglot-mode-map
        ("C-c r" . eglot-rename)
        ("C-c a" . eglot-code-actions)
        ("M-."   . xref-find-definitions)
        ("M-,"   . xref-go-back)
        ("M-?"   . xref-find-references))
  :config
  (setq eglot-autoshutdown t)
  (setq eldoc-echo-area-use-multiline-p nil))

;; =========================================================
;; 2. Flymake (Stock Keystroke-Debounced Diagnostics)
;; =========================================================
(use-package flymake
  :ensure nil
  :bind
  ("M-n"     . flymake-goto-next-error)
  ("M-p"     . flymake-goto-prev-error)
  ("C-c ! l" . flymake-show-buffer-diagnostics)
  ("C-c ! p" . flymake-show-project-diagnostics)
  :config
  ;; Idle delay before querying Eglot/displaying diagnostics (in seconds).
  ;; 0.5s is standard. Raise to 1.0s or 1.5s if you want more breathing room.
  (setq flymake-no-changes-timeout 0.5))

;; =========================================================
;; 3. Native Completions (Vertical Menu & Instant Focus)
;; =========================================================
(setq completion-auto-help 'visible        ; Pop open window immediately on trigger
      completion-auto-select t             ; C-M-i jumps focus directly into candidate list
      completions-format 'one-column       ; Single vertical column instead of horizontal wrapping
      completions-max-height 10            ; Compact 10-line drawer
      completions-detailed t)              ; Display types/signatures next to candidates

;; Close completions buffer cleanly with C-g or q
(keymap-set completion-list-mode-map "C-g" #'quit-window)
(keymap-set minibuffer-mode-map "TAB" #'minibuffer-complete)

;; =========================================================
;; 4. Doc Drawer (Custom *Doc* Bottom Window)
;; =========================================================
(defun my/eglot-doc-drawer ()
  "Pop open a focused, scrollable doc drawer at the bottom matching *Completions* scale."
  (interactive)
  (unless (eglot-current-server)
    (user-error "No active Eglot server in this buffer"))
  (let* ((server (eglot-current-server))
         (hover-info (eglot--request server :textDocument/hover
                                     (eglot--TextDocumentPositionParams)
                                     :timeout 1))
         (contents (and hover-info (plist-get hover-info :contents)))
         (raw-str (cond
                   ((stringp contents) contents)
                   ((and (listp contents) (plist-get contents :value))
                    (plist-get contents :value))
                   (t nil))))
    (if (not raw-str)
        (message "No documentation available at point")
      (let* (;; 1. Extract pure C declaration
             (clean-decl
              (cond
               ((string-match "```c\n\\([^\0]+?\\)\n```" raw-str)
                (match-string 1 raw-str))
               (t (car (last (split-string (string-trim raw-str) "\n" t))))))
             ;; 2. Fontify signature with C-mode colors
             (colored-decl
              (with-temp-buffer
                (insert (string-trim clean-decl))
                (delay-mode-hooks (c-mode))
                (font-lock-ensure)
                (buffer-string)))
             ;; 3. Filter out clangd/glibc noise and that trailing arrow
             (lines (split-string raw-str "\n" t))
             (doc-lines
              (seq-filter
               (lambda (line)
                 (let ((s (string-trim line)))
                   (not (or (string-prefix-p "```" s)
                            (string-prefix-p "function " s)
                            (string-prefix-p "provided by" s)
                            (string-prefix-p "->" s)
                            (string-prefix-p "Parameters:" s)
                            (string-prefix-p "- " s)
                            (string-match-p "cancellation point" s)
                            (string-match-p "__THROW" s)
                            (string-equal s (string-trim clean-decl))))))
               lines))
             ;; Strip any leftover "-> <type>" tokens that leaked into the description
             (clean-body
              (replace-regexp-in-string "^->\\s-*[a-zA-Z0-9_]+\\s-*" ""
                                        (string-join doc-lines "\n")))
             (buf (get-buffer-create "*Doc*"))
             (target-win (selected-window)))
        
        ;; Populate the *Doc* buffer
        (with-current-buffer buf
          (setq buffer-read-only nil)
          (erase-buffer)
          (insert colored-decl "\n\n")
          (when (not (string-empty-p (string-trim clean-body)))
            (insert (propertize (string-trim clean-body) 'face 'completions-annotations) "\n"))
          (goto-char (point-min))
          (special-mode)
          (setq buffer-read-only t)
          ;; Dismiss locally with q or C-g
          (local-set-key (kbd "q")   #'quit-window)
          (local-set-key (kbd "C-g") (lambda ()
                                       (interactive)
                                       (quit-window t))))
        
        ;; Spawn at bottom clamped to 8 lines (same scale as Completions) and jump into it
        (let ((win (display-buffer-at-bottom buf '((window-height . 8)))))
          (select-window win))))))

;; Bind to C-M-'
(keymap-global-set "C-M-'" #'my/eglot-doc-drawer)
