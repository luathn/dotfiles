;;; init.el --- Emacs config -*- lexical-binding: t -*-

;; GC, frame size, bars, and package archives are set in early-init.el

;;; Core

;; Built-in settings
(use-package emacs
  :ensure nil
  :custom
  (ring-bell-function #'ignore)
  (custom-file (expand-file-name "custom.el" user-emacs-directory))
  ;; Keep backup (file~) and auto-save (#file#) files out of project folders
  (backup-directory-alist `(("." . ,(expand-file-name "backups/" user-emacs-directory))))
  (auto-save-file-name-transforms `((".*" ,(expand-file-name "autosaves/" user-emacs-directory) t)))
  :init
  (savehist-mode 1)
  (recentf-mode 1)
  (global-display-line-numbers-mode 1)
  (blink-cursor-mode 0)
  (set-face-attribute 'default nil :family "JetBrainsMono NFM" :height 130 :weight 'light)
  ;; Code blocks use fixed-pitch (Menlo by default); match the default font
  (set-face-attribute 'fixed-pitch nil :family "JetBrainsMono NFM" :height 1.0)
  (load custom-file 'noerror)
)

;; MacOS
(use-package exec-path-from-shell
  :ensure t
  :if (memq window-system '(mac ns))
  :config
  (exec-path-from-shell-initialize)
)

(when (memq window-system '(mac ns))
  (setq ns-pop-up-frames nil
        native-comp-async-report-warnings-errors nil))

;; Theme (modus-themes is built into Emacs)
(use-package modus-themes
  :ensure nil
  :init
  (require-theme 'modus-themes)
  :custom
  (modus-themes-mixed-fonts t)
  (modus-themes-italic-constructs t)
  :config
  (load-theme 'modus-operandi :no-confirm))

;;; Evil

(use-package evil
  :ensure t
  :custom
  (evil-want-keybinding nil)
  (evil-want-C-u-scroll t)
  :config
  (evil-set-undo-system 'undo-redo)
  (evil-set-leader '(normal visual motion) (kbd "SPC"))
  ;; Leader key
  (evil-define-key '(normal visual) 'global
    (kbd "<leader>ff") 'find-file
    (kbd "<leader>tc") 'tab-new
    (kbd "<leader>tq") 'tab-close
  )
  ;; evil-collection-unimpaired binds these too, but its minor mode is never
  ;; enabled in buffers that skip major mode hooks (EgtMMS playlist, *GNU Emacs*)
  (evil-define-key '(normal visual) 'global
    (kbd "[b") 'evil-prev-buffer
    (kbd "]b") 'evil-next-buffer
  )
  (evil-mode 1)
)

(use-package evil-nerd-commenter
  :ensure t
  :config
  (define-key evil-normal-state-map "gc" 'evilnc-comment-operator)
  (evilnc-default-hotkeys nil t)
)

(use-package evil-collection
  :after evil
  :ensure t
  :custom
  ;; Keep SPC free for the evil leader key
  (evil-collection-key-blacklist '("SPC"))
  (evil-collection-magit-want-horizontal-movement t)
  :config
  (define-key evil-normal-state-map (kbd "gI") 'eglot-find-implementation)
  (evil-collection-init)
  (with-eval-after-load 'evil-collection-magit
    (evil-define-key 'normal magit-mode-map (kbd "p") nil))
)

(use-package evil-surround
  :ensure t
  :config
  (global-evil-surround-mode 1))

;;; Minibuffer completion

(use-package vertico
  :ensure t
  :bind
  (:map vertico-map
        ("C-k" . kill-whole-line)
        ("DEL" . vertico-directory-delete-char)
        ("M-[" . vertico-repeat-previous)
	("M-]" . vertico-repeat-next)
	("C-v" . my/embark-open-in-vsplit)
	("C-s" . my/embark-open-in-split-below)
	("C-o" . my/embark-open-in-other-window)
  )
  :custom
  (vertico-cycle t)
  (vertico-multiform-categories
   '((consult-grep buffer)
     ))
  :hook
  (minibuffer-setup-hook . vertico-repeat-save)
  :init
  (vertico-mode)
  (global-set-key "\M-R" #'vertico-repeat)
  (vertico-multiform-mode 1)
)

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (orderless-matching-styles '(orderless-flex))
  ;; Eglot sets its own style for these categories; use orderless instead
  (completion-category-overrides '((eglot (styles orderless))
                                   (eglot-capf (styles orderless))))
)

(use-package consult
  :ensure t
  :init
  (evil-define-key '(normal visual) 'global
    (kbd "<leader>.") 'consult-buffer
    (kbd "<leader>,") 'consult-project-buffer
    (kbd "<leader>/") 'consult-line
    (kbd "<leader>bb") 'consult-buffer
    (kbd "<leader>sg") 'consult-ripgrep
    (kbd "<leader>so") 'consult-outline)
  :custom
  (consult-preview-key "C-<return>")
  (consult-narrow-key "<") ;; "C-+"
)

(use-package embark
  :ensure t
  :bind
  (("C-." . embark-act)         ;; pick some comfortable binding
   ("C-;" . embark-dwim)        ;; good alternative: M-.
   ("C-h B" . embark-bindings)) ;; alternative for `describe-bindings'
  :init
  ;; Optionally replace the key help with a completing-read interface
  (setq prefix-help-command #'embark-prefix-help-command)
  (defun my/embark-open-in-split (window-fn)
    "Open the current minibuffer candidate in the window returned by WINDOW-FN."
    (require 'embark)
    (let* ((target (or (car (embark--targets)) (user-error "No target found")))
           (open (pcase (plist-get target :type)
                   ('file #'find-file)
                   ('buffer #'switch-to-buffer)
                   ('bookmark #'bookmark-jump)
                   (type (user-error "Cannot open %s in a split" type)))))
      (embark--act (lambda ()
                     (interactive)
                     (select-window (funcall window-fn))
                     (call-interactively open))
                   target t)))
  (defun my/embark-open-in-vsplit ()
    "Open the current minibuffer candidate in a vertical split."
    (interactive)
    (my/embark-open-in-split #'split-window-right))
  (defun my/embark-open-in-split-below ()
    "Open the current minibuffer candidate in a horizontal split."
    (interactive)
    (my/embark-open-in-split #'split-window-below))
  (defun my/embark-open-in-other-window ()
    "Open the current minibuffer candidate in the other window.
Split to the right when there is only one window."
    (interactive)
    (my/embark-open-in-split
     (lambda ()
       (let ((win (next-window)))
         (if (eq win (selected-window)) (split-window-right) win)))))
  :config
  ;; ;; Hide the mode line of the Embark live/completions buffers
  (add-to-list 'display-buffer-alist
               '("\\`\\*Embark Collect \\(Live\\|Completions\\)\\*"
                 nil
                 (window-parameters (mode-line-format . none))))
)

;; Consult users will also want the embark-consult package.
(use-package embark-consult
  :ensure t ; only need to install it, embark loads it after consult if found
)

;;; In-buffer completion

(use-package corfu
  :ensure t
  :custom
  ;; TAB indents first; if the line is already indented, it opens completion
  (tab-always-indent 'complete)
  (corfu-cycle t)
  :bind
  (:map corfu-map
        ([tab] . corfu-next)
        ([backtab] . corfu-previous))
  :init
  (global-corfu-mode)
)

(use-package cape
  :ensure t
  :hook (eglot-managed-mode . my/eglot-capf)
  :init
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-file)
  ;; Refresh eglot candidates on each keystroke
  (advice-add 'eglot-completion-at-point :around #'cape-wrap-buster)
  (defun my/eglot-capf ()
    "Use file, eglot and dabbrev completion in eglot buffers."
    (setq-local completion-at-point-functions
                (list #'cape-file
                      (cape-capf-super
                       #'eglot-completion-at-point
                       #'cape-dabbrev))))
)

;;; Programming

;; Treesitter
(use-package treesit-auto
  :ensure t
  :custom
  (treesit-auto-install 'prompt)
  (treesit-auto-langs '(go ruby lua python javascript typescript))
  :config
  (treesit-auto-add-to-auto-mode-alist treesit-auto-langs)
  (global-treesit-auto-mode)
)

;; Lsp
(use-package eglot
  :ensure t
  :custom
  (eglot-ignored-server-capabilities '(:documentHighlightProvider))
  (eglot-sync-connect 0)
  :hook ((go-ts-mode . eglot-ensure))
  :config
  (fset #'jsonrpc--log-event #'ignore)
  (setq eglot-events-buffer-size 0)
  ;; Use these settings if eldoc feels annoying
  ;; (remove-hook 'eldoc-display-functions 'eldoc-display-in-echo-area) ; Hide eldoc in minibuffer
  ;; (eglot-managed-mode . (lambda () (eldoc-mode -1)))
  ;; (evil-define-key 'normal eglot-mode-map (kbd "K") #'eldoc)
)

(use-package flymake
  :config
  (evil-define-key 'normal flymake-mode-map
    (kbd "]d") 'flymake-goto-next-error
    (kbd "[d") 'flymake-goto-prev-error)
)

;;; Project, search and Git

;; Project.el config
(use-package project
  :init
  (evil-define-key '(normal visual motion) 'global
    (kbd "<leader>SPC") 'project-find-file
    (kbd "<leader>pp") 'project-switch-project)
  :custom
  ;; Skip the untracked-file scan (git ls-files -o); slow in large repos
  ;; (project-vc-include-untracked nil)
  (project-mode-line t)
  (project-switch-commands '((project-find-file "Find file" "f")
			     (project-find-dir "Find dir" "d")
			     (project-dired "Dired" "D")
			     (consult-ripgrep "ripgrep" "g")
			     (magit-project-status "Magit" "m")))
)

;; Magit
(use-package magit
  :ensure t
  :init
  (evil-define-key '(normal visual motion) 'global
    (kbd "<leader>gg") 'magit-status)
  :custom
  (magit-diff-refine-hunk 'all)
)

(use-package deadgrep
  :ensure t
)

;;; Terminal and AI

(use-package ghostel
  :ensure t)

(use-package evil-ghostel
  :ensure t
  :after (ghostel evil)
  :hook (ghostel-mode . evil-ghostel-mode)
)

(use-package claude-code-ide
  :vc (:url "https://github.com/manzaltu/claude-code-ide.el" :rev :newest)
  :bind ("C-c C-'" . claude-code-ide-menu) ; Set your favorite keybinding
  :custom
  (claude-code-ide-terminal-backend 'ghostel)
  :config
  (claude-code-ide-emacs-tools-setup))

;;; Apps

(use-package doc-view
  :ensure nil
  :custom
  (doc-view-resolution 200))

(use-package emms
  :ensure t
  :init
  (evil-define-key '(normal visual) 'global
    (kbd "<leader>mm") 'emms
    (kbd "<leader>mx") 'emms-pause
    (kbd "<leader>m<") 'emms-seek-backward
    (kbd "<leader>m>") 'emms-seek-forward)
  :custom
  (emms-seek-seconds 3)
  (emms-player-list '(emms-player-mpv))
  :config
  (emms-all)
  (defvar-keymap emms-seek-repeat-map
    :repeat t
    "<" #'emms-seek-backward
    ">" #'emms-seek-forward)
  (repeat-mode 1)
)

(use-package newsticker
  :ensure nil
  :custom
  (newsticker-url-list
   '(("Reddit Emacs" "https://www.reddit.com/r/emacs.rss" nil nil nil))))

;;; Test
