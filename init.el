;; -*- lexical-binding: nil; -*-

(setq custom-file (locate-user-emacs-file "custom-variables.el"))
(load custom-file 'noerror 'nomessage)
(setq inhibit-startup-message t)
(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(global-eldoc-mode -1)

(which-key-mode 1)
(column-number-mode 1)

;; https://stackoverflow.com/a/2680682
(setq backup-directory-alist '(("." . "~/.config/emacs/backup"))
      backup-by-copying t	       ; Don't delink hardlinks
      version-control t		       ; Use version numbers on backups
      delete-old-versions t	       ; Automatically delete excess backups
      kept-new-versions 20	       ; how many of the newest versions to keep
      kept-old-versions 5	       ; and how many of the old
      )

;; Increase garbage collector memory threshold
(setq gc-cons-threshold (* 100 1024 1024))

;; 3 lines per scroll, don't increase speed
(setq mouse-wheel-scroll-amount '(3 ((shift) . 1)))
(setq mouse-wheel-progressive-speed nil)

(setq next-line-add-newlines t)
(setq-default fill-column 80)

(setq visible-bell t)

(blink-cursor-mode 0)
(recentf-mode 1)
(defalias 'yes-or-no-p 'y-or-n-p)

(setq display-line-numbers 'relative
      display-line-numbers-width-start t
      compilation-scroll-output 'first-error)

(defvar ctl-quote-map (make-sparse-keymap))
(keymap-global-set "C-'" ctl-quote-map)

(add-to-list 'custom-theme-load-path "~/.config/emacs/themes")

;;; Packages configuration (use-package, package lists)
(require 'package)

(package-initialize)
(add-to-list 'package-archives '("gnu" . "https://elpa.gnu.org/packages/") t)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

(require 'use-package)
;; (setq use-package-always-ensure t) ; Install the packages, useful for fresh installation

;;; Packages installation/setup
(use-package tree-sitter
  :defer t)

(use-package tree-sitter-langs
  :defer t)

(use-package ivory-themes
  :ensure t
  :vc (:url "https://github.com/khzaw/ivory-themes.git"
	    :rev :newest)
  :demand t
  :custom
  (ivory-themes-bold-constructs t)
  (ivory-themes-italic-constructs nil)
  :config
  (load-theme 'ivory-light t))

(use-package diminish)

(use-package magit
  :defer t)

(use-package org
  :config
  (nconc org-modules
       '(
	 org-habit
	 ))
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((python . t)))
  (define-key org-mode-map (kbd "C-'") nil))

(use-package projectile
  :init
  (projectile-mode 1)
  :bind (:map projectile-mode-map
	 ("C-' p" . projectile-command-map))
  :config
  (setq projectile-run-use-comint-mode t))

(use-package dashboard
  :config
  (define-key dashboard-mode-map "n" 'next-line)
  (define-key dashboard-mode-map "p" 'previous-line)
  (define-key dashboard-mode-map "j" 'next-line)
  (define-key dashboard-mode-map "k" 'previous-line)
  (setq dashboard-item-shortcuts '((recents . "r")
				   (projects . "o")))
  (dashboard-setup-startup-hook)
  (setq initial-buffer-choice (lambda () (get-buffer-create dashboard-buffer-name)))
  (setq dashboard-startup-banner '(logo))
  (setq dashboard-center-content t)
  (setq dashboard-vertically-center-content t)
  (setq dashboard-projects-backend 'projectile)
  (setq dashboard-items '((projects . 5)
			  (recents . 15))))

(use-package exec-path-from-shell
  :config
  (when (memq window-system '(mac ns x))
    (exec-path-from-shell-initialize)))

(use-package vterm
  :defer t)

(use-package ligature
  :config
  (ligature-set-ligatures 'prog-mode
			  '("++" "+++" "--" "---" "~~" ";;" "!!" "&&" "%%" "{|" "|}" "[|" "|]" "|>" "<|"
			    "<>" "</" "</>" "/>" "<<" "<<<" "<=" ">=" "<*>" "***" "/**" "/*" "#[" "]#"
			    "#(" "#{" "#[" "#!" "//" "///" "!=" "!==" ":=" "::=" ".=" "..=" ":=" "/="
			    ".." "..." ".<" ".?" "::" ":::")))

(use-package lsp-mode
  :defer t
  :config
  (local-unset-key (kbd "s-l"))
  (define-key lsp-mode-map (kbd "C-' l") 'lsp-command-map)
  (setq lsp-enable-on-type-formatting nil))

(use-package lsp-ui
  :defer t)

(use-package lsp-java
  :defer t
  :config
  (add-hook 'java-mode-hook 'lsp))

(use-package nasm-mode
  :defer t
  :init
  (setq company-backends '(company-dabbrev-code)))

(use-package rust-mode
  :config
  (setq rustic-lsp-setup-p nil)
  :defer t)

(use-package geiser
  :defer t)

(use-package geiser-chez
  :defer t
  :config
  (setq geiser-chez-binary "chez"))

(use-package paredit
  :hook ((lisp-data-mode lisp-mode scheme-mode) . paredit-mode)
  :defer t)

(use-package company
  :init
  (setq company-idle-delay nil)
  :config
  (keymap-set prog-mode-map "<tab>" #'company-indent-or-complete-common)
  :hook
  ((prog-mode) . company-mode))

(use-package try
  :defer t)

(use-package counsel
  :config
  (keymap-global-set "M-x" 'counsel-M-x)
  (keymap-global-set "C-s" 'swiper))

(use-package avy
  :config
  (keymap-global-set "C-' c" 'avy-goto-char-timer))

(use-package treemacs
  :defer t
  :config
  (keymap-global-set "C-' t" 'treemacs))

(use-package deft
  :config
  (setq deft-directory "~/docs/notes"
	deft-extension "md"
	deft-text-mode 'markdown-mode)
  (keymap-global-set "<f10>" 'deft))

(add-hook 'text-mode-hook 'visual-line-mode)
(add-hook 'org-mode-hook 'org-indent-mode)
(add-hook 'prog-mode-hook 'display-line-numbers-mode)

(keymap-global-set "C-<f5>" 'compile)
(keymap-global-set "<f5>" 'recompile)
(keymap-global-set "<f8>" 'bitya/toggle-theme)

(keymap-global-set "C-x k" 'kill-current-buffer)
(keymap-global-set "C-x C-b" 'ibuffer)

(defun bitya/toggle-theme ()
  "Toggle between light and dark themes"
  (interactive)
  (let ((current (car custom-enabled-themes)))
    (mapc #'disable-theme custom-enabled-themes)
    (load-theme (if (eq current 'ivory-light) 'ivory-dark 'ivory-light) t)
    (message "Switched to %s" (car custom-enabled-themes))))

;; Font gets super small for some reason if this line is somewhere above
(set-face-attribute 'default nil
		    :family "Lilex Nerd Font"
		    :height 100)
