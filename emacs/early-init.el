;;; early-init.el --- Early Emacs config -*- lexical-binding: t -*-

;; Disable GC during startup, then restore a high threshold
;; (fewer GC pauses when commands allocate many strings, e.g. project file lists)
(setq gc-cons-threshold most-positive-fixnum)
(add-hook 'emacs-startup-hook
          (lambda () (setq gc-cons-threshold (* 64 1024 1024))))
(setq read-process-output-max (* 1024 1024))

;; Frame size and look, applied before the first frame is drawn
(setq frame-inhibit-implied-resize t)
(add-to-list 'default-frame-alist '(height . 65))
(add-to-list 'default-frame-alist '(width . 200))

;; Disable menu bar, tool bar, and scroll bars
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(setq menu-bar-mode nil
      tool-bar-mode nil
      scroll-bar-mode nil)

;; Package archives (Emacs calls `package-initialize' after this file)
(setq package-archives
      '(("gnu elpa" . "https://elpa.gnu.org/packages/")
        ("nongnu"   . "https://elpa.nongnu.org/nongnu/")
        ("melpa"    . "https://melpa.org/packages/"))
      package-archive-priorities
      '(("gnu elpa" . 20)
        ("nongnu"   . 17)
        ("melpa"    . 15)))
