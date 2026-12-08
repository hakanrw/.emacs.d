;; -*- lexical-binding: t; -*-

(require 'comint)

;; --- PAGER (Read-Only) ---

(defun my/shell-open-pager (filepath)
  "Open FILEPATH full screen in view-mode, restore window setup and delete temp file on kill."
  (let* ((file (string-trim filepath))
         (buf (find-file-noselect file))
         (orig-wconf (current-window-configuration)))
    (when (file-exists-p file)
      (with-current-buffer buf
        (view-mode 1)
        (add-hook 'kill-buffer-hook
                  (lambda ()
                    (when (file-exists-p file)
                      (delete-file file))
                    (set-window-configuration orig-wconf))
                  nil t)
        (local-set-key (kbd "q")   #'kill-current-buffer)
        (local-set-key (kbd "C-c") #'kill-current-buffer))
      (switch-to-buffer buf))))

;; --- EDITOR (Read/Write) ---

(defun my/shell-open-editor (filepath lockfile)
  "Open FILEPATH full screen for editing. Deletes LOCKFILE on buffer exit to release bash."
  (let* ((file (string-trim filepath))
         (lock (string-trim lockfile))
         (buf (find-file-noselect file))
         (orig-wconf (current-window-configuration)))
    (with-current-buffer buf
      (add-hook 'kill-buffer-hook
                (lambda ()
                  (when (buffer-modified-p)
                    (save-buffer))
                  (when (file-exists-p lock)
                    (delete-file lock))
                  (set-window-configuration orig-wconf))
                nil t)
      ;; C-c C-c saves and finishes
      (local-set-key (kbd "C-c C-c")
                     (lambda ()
                       (interactive)
                       (save-buffer)
                       (kill-current-buffer)))
      ;; C-c C-k aborts without saving changes
      (local-set-key (kbd "C-c C-k")
                     (lambda ()
                       (interactive)
                       (set-buffer-modified-p nil)
                       (kill-current-buffer))))
    (switch-to-buffer buf)))

;; --- Comint Filter Dispatcher ---

(defun my/comint-custom-filter (text)
  "Intercept :::PAGER:...::: and :::EDITOR:...::: tokens from shell output."
  (cond
   ;; Match EDITOR: file|lock
   ((string-match ":::EDITOR:\\([^|]+\\)|\\([^\n\r]+\\):::\n?" text)
    (let ((file (match-string 1 text))
          (lock (match-string 2 text)))
      (run-at-time 0 nil #'my/shell-open-editor file lock)
      (replace-match "" t t text)))

   ;; Match PAGER: file
   ((string-match ":::PAGER:\\([^\n\r]+\\):::\n?" text)
    (let ((file (match-string 1 text)))
      (run-at-time 0 nil #'my/shell-open-pager file)
      (replace-match "" t t text)))

   (t text)))

;; Install the filter
(remove-hook 'comint-output-filter-functions #'my/comint-custom-filter)
(add-hook 'comint-output-filter-functions #'my/comint-custom-filter)

;; --- Environment Variables ---

;; PAGER reads stdin into temp file, prints PAGER token, waits for temp file deletion
(setenv "PAGER" "bash -c 't=$(mktemp /tmp/epager.XXXXXX); cat > \"$t\"; printf \":::PAGER:%s:::\\n\" \"$t\"; while [ -f \"$t\" ]; do sleep 0.1; done'")
(setenv "GIT_PAGER" (getenv "PAGER"))

(setenv "EDITOR" "bash -c 'f=$(readlink -f \"$1\"); l=$(mktemp /tmp/eedit.XXXXXX); printf \":::EDITOR:%s|%s:::\\n\" \"$f\" \"$l\"; while [ -f \"$l\" ]; do sleep 0.1; done' _")
(setenv "GIT_EDITOR" (getenv "EDITOR"))
