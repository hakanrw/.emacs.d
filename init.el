;;(use-package benchmark-init
;;  :ensure t
;;  :init (benchmark-init/activate)
;;  :hook (after-init . benchmark-init/deactivate))

(load (expand-file-name "scripts/packages.el" user-emacs-directory))
(load (expand-file-name "scripts/theme.el" user-emacs-directory))
(load (expand-file-name "scripts/code.el" user-emacs-directory))
(load (expand-file-name "scripts/shell.el" user-emacs-directory))
(load (expand-file-name "scripts/dired.el" user-emacs-directory))
;;(load (expand-file-name "scripts/vt.el" user-emacs-directory))
(load (expand-file-name "scripts/tabs.el" user-emacs-directory))
(load (expand-file-name "scripts/pager.el" user-emacs-directory))
(load (expand-file-name "scripts/lsp.el" user-emacs-directory))
(load (expand-file-name "scripts/backups.el" user-emacs-directory))

(setq inhibit-redisplay nil)

(global-set-key (kbd "C-c x") 'shell)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages '(auctex glsl-mode magit markdown-mode pdf-tools)))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(tab-bar ((t (:inherit mode-line :background "#1e1e1e" :foreground "#c0c0c0"))))
 '(tab-bar-tab ((t (:background "#3e3e3e" :foreground "#ffffff" :weight bold))))
 '(tab-bar-tab-inactive ((t (:background "#1e1e1e" :foreground "#888888")))))
