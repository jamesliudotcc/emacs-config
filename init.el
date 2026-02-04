;;; init.el --- Basic Emacs config -*- lexical-binding: t; -*-

;; Symlink example:
;;   ln -sf /path/to/this/repo/init.el ~/.emacs.d/init.el

;; ----------------------------
;; Basics
;; ----------------------------

(setq inhibit-startup-screen t
      ring-bell-function 'ignore
      use-dialog-box nil
      visible-bell nil)

(defconst my/user-emacs-dir-usable-p
  (and (file-directory-p user-emacs-directory)
       (file-writable-p user-emacs-directory)))

(when my/user-emacs-dir-usable-p
  (save-place-mode 1)
  (savehist-mode 1)
  (recentf-mode 1))

(show-paren-mode 1)
(electric-pair-mode 1)
(global-auto-revert-mode 1)

(setq create-lockfiles nil)

(unless noninteractive
  (require 'server)
  (unless (server-running-p)
    (server-start)))

(let ((backup-dir (expand-file-name "backups/" user-emacs-directory))
      (autosave-dir (expand-file-name "auto-saves/" user-emacs-directory)))
  (when my/user-emacs-dir-usable-p
    (ignore-errors
      (make-directory backup-dir t)
      (make-directory autosave-dir t)
      (setq backup-directory-alist `(("." . ,backup-dir))
            auto-save-file-name-transforms `((".*" ,autosave-dir t))))))

;; ----------------------------
;; UI (works in GUI + terminal)
;; ----------------------------

(menu-bar-mode 1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))

(column-number-mode 1)
(global-hl-line-mode 1)

(setq display-line-numbers-type 'absolute)
(global-display-line-numbers-mode 1)
(dolist (hook '(term-mode-hook
                vterm-mode-hook
                eshell-mode-hook
                shell-mode-hook
                minibuffer-setup-hook))
  (add-hook hook (lambda () (display-line-numbers-mode 0))))

;; Mouse support in terminal (in GUI it's already on).
(unless (display-graphic-p)
  (xterm-mouse-mode 1)
  (mouse-wheel-mode 1))

;; ----------------------------
;; Packages (package.el + MELPA)
;; ----------------------------

(require 'package)
(setq package-archives
      '(("gnu"   . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa" . "https://melpa.org/packages/")))

(unless (bound-and-true-p package--initialized)
  (package-initialize))

(defvar my/package-refreshed nil)

(defun my/ensure-package (pkg)
  "Install PKG if missing (skips installs in batch/noninteractive sessions)."
  (unless (package-installed-p pkg)
    (if noninteractive
        (message "Package %S missing; start Emacs interactively to auto-install it" pkg)
      (unless my/package-refreshed
        (condition-case err
            (progn
              (package-refresh-contents)
              (setq my/package-refreshed t))
          (error (message "Package refresh failed: %s" (error-message-string err)))))
      (condition-case err
          (package-install pkg)
        (error (message "Package install %S failed: %s" pkg (error-message-string err)))))))

;; ----------------------------
;; Theme
;; ----------------------------

(my/ensure-package 'atom-one-dark-theme)

(defun my/load-theme ()
  (mapc #'disable-theme custom-enabled-themes)
  (or (ignore-errors (load-theme 'atom-one-dark t) t)
      (ignore-errors (load-theme 'one-dark t) t)
      (ignore-errors
        (setq modus-themes-bold-constructs nil
              modus-themes-italic-constructs t
              modus-themes-org-blocks 'gray-background)
        (load-theme 'modus-vivendi-tinted t)
        t)
      (ignore-errors (load-theme 'modus-vivendi t) t)
      (ignore-errors (load-theme 'wombat t) t)))

(my/load-theme)

;; ----------------------------
;; Org mode
;; ----------------------------

(setq org-directory (expand-file-name "~/org/")
      org-default-notes-file (expand-file-name "inbox.org" org-directory)
      org-startup-indented t
      org-hide-emphasis-markers t
      org-log-done 'time)

(add-hook 'org-mode-hook #'visual-line-mode)
(define-key global-map (kbd "C-c a") #'org-agenda)
(define-key global-map (kbd "C-c c") #'org-capture)

;; ----------------------------
;; Magit
;; ----------------------------

(my/ensure-package 'magit)
(define-key global-map (kbd "C-x g") #'magit-status)

;; ----------------------------
;; Racket + Parinfer (Rust)
;; ----------------------------

(my/ensure-package 'racket-mode)
(my/ensure-package 'parinfer-rust-mode)

(defun my/racket-usable-p ()
  "Return non-nil when the `racket' executable can run successfully."
  (let ((racket (executable-find "racket")))
    (and racket
         (= 0 (call-process racket nil nil nil "--version")))))

(add-hook 'parinfer-rust-mode-hook
          (lambda ()
            (when (fboundp 'electric-pair-local-mode)
              (electric-pair-local-mode -1))))

(with-eval-after-load 'racket-mode
  (when (my/racket-usable-p)
    (add-hook 'racket-mode-hook #'racket-xp-mode)
    (setq racket-program (executable-find "racket")))
  (add-hook 'racket-mode-hook #'parinfer-rust-mode)
  (unless (my/racket-usable-p)
    (message "Racket executable not usable; racket-mode REPL features disabled (check your `racket` install).")))

;;; init.el ends here
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages '(atom-one-dark-theme magit parinfer-rust-mode racket-mode)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
