(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
;; Comment/uncomment this line to enable MELPA Stable if desired.  See `package-archive-priorities`
;; and `package-pinned-packages`. Most users will not need or want to do this.
;;(add-to-list 'package-archives '("melpa-stable" . "https://stable.melpa.org/packages/") t)
(package-initialize)

;; 1. Install and configure AUCTeX
(use-package auctex
  :ensure t
  :defer t
  :config
  (setq TeX-auto-save t)
  (setq TeX-parse-self t)
  ;; Ensure it defaults to PDF mode
  (setq-default TeX-PDF-mode t))

(use-package pdf-tools
  :ensure t
  :config
  ;; Initialize the pdf-tools pipeline
  (pdf-tools-install)
  
  ;; Force AUCTeX to route previews here
  (setq TeX-view-program-selection '((output-pdf "PDF Tools")))
  (setq TeX-view-program-list '(("PDF Tools" "TeX-pdf-tools-sync-view")))
  
  ;; Auto-refresh the PDF buffer on compilation finish
  (add-hook 'TeX-after-compilation-finished-functions
            #'TeX-revert-document-buffer)

  ;; FIX: Murder the line numbers inside the PDF view buffer
  (add-hook 'pdf-view-mode-hook (lambda () (display-line-numbers-mode -1))))

;; FIX: Silence the native compilation warnings popup buffer completely
(setq native-comp-async-report-warnings-errors 'silent)

;; 2. Magit & Shell Editor Integration
(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status))

(setenv "EDITOR" "with-editor-sleeping-editor")


(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" . markdown-mode)
  :custom
  ;; Make headings larger according to their level.
  (markdown-header-scaling t)
  (markdown-header-scaling-values
   '(1.8 1.5 1.3 1.15 1.0 1.0))

  ;; Keep Markdown syntax characters visible.
  (markdown-hide-markup nil)

  :hook
  (markdown-mode . visual-line-mode))


(with-eval-after-load 'markdown-mode
  (custom-set-faces
   ;; Comfortable reading text
   '(markdown-plain-text-face
     ((t (:foreground "#C8C6C3"))))

   ;; Headings: warm neutral, subtle hierarchy
   '(markdown-header-face-1
     ((t (:foreground "#E2DDD5" :weight bold :height 1.65))))
   '(markdown-header-face-2
     ((t (:foreground "#D5D0C9" :weight bold :height 1.35))))
   '(markdown-header-face-3
     ((t (:foreground "#C8C3BC" :weight bold :height 1.18))))
   '(markdown-header-face-4
     ((t (:foreground "#C8C3BC" :weight bold))))

   ;; Markdown punctuation remains visible
   '(markdown-markup-face
     ((t (:foreground "#777773"))))
   '(markdown-header-delimiter-face
     ((t (:foreground "#777773"))))

   ;; Blockquotes
   '(markdown-blockquote-face
     ((t (:foreground "#B4B1AC" :slant normal))))

   ;; Bold / italic
   '(markdown-bold-face
     ((t (:foreground "#E0DDD8" :weight bold))))
   '(markdown-italic-face
     ((t (:foreground "#CDC9C3" :slant italic))))

   ;; Links: understated blue
   '(markdown-link-face
     ((t (:foreground "#9BB4C5" :underline t))))
   '(markdown-url-face
     ((t (:foreground "#929DA5"))))

   ;; Code
   '(markdown-code-face
     ((t (:foreground "#C8B6A8" :background "#2C2C2C"))))

   ;; Lists
   '(markdown-list-face
     ((t (:foreground "#A7A5A0"))))))
