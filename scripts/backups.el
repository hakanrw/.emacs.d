;; 1. Keep backups in a dedicated directory
(setq backup-directory-alist `(("." . ,(expand-file-name "saves/" user-emacs-directory))))
(setq backup-by-copying t)      ; Don't clobber symlinks
(setq delete-old-versions t     ; Clean up excess backups automatically
      kept-new-versions 6
      kept-old-versions 2
      version-control t)        ; Use version numbers on backups

;; 2. Keep auto-save files (#file#) in the same directory
(make-directory (expand-file-name "saves/" user-emacs-directory) t)
(setq auto-save-file-name-transforms
      `((".*" ,(expand-file-name "saves/" user-emacs-directory) t)))

;; 3. Stop creating .#lockfiles (safe if you're the only one editing your files)
(setq create-lockfiles nil)
