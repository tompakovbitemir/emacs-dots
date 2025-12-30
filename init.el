(setq custom-file (locate-user-emacs-file "custom-variables.el"))
(load custom-file 'noerror 'nomessage)
(setq inhibit-startup-message t)
(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)

(which-key-mode 1)
(column-number-mode 1)

;; Increase garbage collector memory threshold
(setq gc-cons-threshold (* 1024 1024))

;; 3 lines per scroll, don't increase speed
(setq mouse-wheel-scroll-amount '(3 ((shift) . 1)))
(setq mouse-wheel-progressive-speed nil)

(blink-cursor-mode 0)
(recentf-mode 1)
(defalias 'yes-or-no-p 'y-or-n-p)

(setq display-line-numbers 'relative
      display-line-numbers-width-start t
      compilation-scroll-output 'first-error)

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
(use-package magit
  :defer t)

(use-package org
  :config
  (nconc org-modules
       '(
	 org-habit
	 )))

(use-package dashboard
  :config
  (define-key dashboard-mode-map "n" 'next-line)
  (define-key dashboard-mode-map "p" 'previous-line)
  (dashboard-setup-startup-hook)
  (setq initial-buffer-choice (lambda () (get-buffer-create dashboard-buffer-name)))
  (setq dashboard-startup-banner '(logo))
  (setq dashboard-center-content t)
  (setq dashboard-vertically-center-content t)
  (setq dashboard-items nil))

(use-package exec-path-from-shell
  :config
  (when (memq window-system '(mac ns x))
    (exec-path-from-shell-initialize)))

(use-package lsp-mode
  :hook ((cc-mode zig-mode rust-mode python-mode go-mode) . lsp-deferred))

(use-package lsp-ui
  :defer t)

(use-package go-mode
  :defer t)

(use-package rust-mode
  :defer t)

(use-package geiser
  :defer t)

(use-package geiser-racket
  :defer t)

(use-package company
  :config (global-company-mode))

(use-package try
  :defer t)

(use-package counsel
  :config
  (global-set-key (kbd "M-x") 'counsel-M-x)
  (global-set-key (kbd "C-s") 'swiper))

(use-package avy)

(use-package darkroom
  :defer t)

(use-package elfeed
  :defer t
  :config
  (global-set-key (kbd "C-x w") 'elfeed))

(add-hook 'text-mode-hook 'visual-line-mode)
(add-hook 'org-mode-hook 'org-indent-mode)
(add-hook 'prog-mode-hook 'display-line-numbers-mode)

(defvar ctl-quote-map (make-sparse-keymap))
(global-set-key (kbd "C-'") ctl-quote-map)

(global-set-key (kbd "C-' c") 'avy-goto-char-timer)
(global-set-key (kbd "C-' l") 'avy-goto-line)

(global-set-key (kbd "<f8>") 'recompile)
(global-set-key (kbd "<f9>") 'bitya/toggle-theme)

(load-theme 'leuven)

(defun bitya/toggle-theme ()
  "Toggle between light and dark themes"
  (interactive)
  (let ((current (car custom-enabled-themes)))
    (mapc #'disable-theme custom-enabled-themes)
    (load-theme (if (eq current 'leuven) 'leuven-dark 'leuven) t)
    (message "Switched to %s" (car custom-enabled-themes))))

;; Font gets super small for some reason if this line is somewhere above
(set-face-attribute 'default nil :family "Hack" :height 115)
