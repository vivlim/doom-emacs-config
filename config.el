;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setq user-full-name "Viv"
      user-mail-address "viv@vvn.space")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
(setq doom-font (font-spec :family "ComicCode Nerd Font" :size 13 :weight 'semi-light))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-moonlight)
;; Specify both a dark and light theme, like so and Doom will choose which one
;; to load based on your system light/dark setting:
;;
;;   (setq doom-theme '(doom-one   . doom-one-light))   ; (DARK . LIGHT)
;;
;; If you want more pro-active theme switching based on OS light/dark mode, look
;; up the `auto-dark' package.

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")

(add-to-list 'auto-mode-alist '("\\.csproj\\'" . nxml-mode))

(require 'which-key)
(setq which-key-idle-delay 0.1)

;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

(map! :map doom-leader-open-map
                       :desc "Open journalctl" "j" #'journalctl)

;; journalctl mode's bindings take precedence.
(with-eval-after-load 'journalctl-mode
  (evil-make-overriding-map journalctl-mode-map 'normal))

(after! evil
  (setopt evil-escape-key-sequence "jk"))

(setq vc-handled-backends '(Git))
(setq remote-file-name-inhibit-locks t
      tramp-use-scp-direct-remote-copying t
      remote-file-name-inhibit-auto-save-visited t)
(connection-local-set-profile-variables
 'remote-direct-async-process
 '((tramp-direct-async-process . t)))

(connection-local-set-profiles
 '(:application tramp :protocol "scp")
 'remote-direct-async-process)

(setq magit-tramp-pipe-stty-settings 'pty)

;; (after! 'eglot
;;   (add-to-list 'eglot-server-programs
;;                '((rust-ts-mode rust-mode) .
;;                  ("rust-analyzer" :initializationOptions (:check (:command "clippy"))))))
;; (after! lsp-rust
;;   (setq! lsp-rust-analyzer-display-chaining-hints t)
;;   (setq! lsp-rust-analyzer-max-inlay-hint-length 25)
;;   (setq! lsp-rust-analyzer-proc-macro-enable t)
;;   (setq! lsp-inlay-hint-enable t)
;;   (setq! lsp-rust-analyzer-cargo-watch-command "clippy"))


(defun viv-banner-ascii ()
  (let* ((banner '(" ___________________________  "
                   "(                      > '.')>"
                   " ¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯¯  "))
         (longest-line (apply #'max (mapcar #'length banner))))
    (put-text-property
     (point)
     (dolist (line banner (point))
       (insert (+dashboard-center
                (concat line (make-string (max 0 (- longest-line (length line))) 32)))
               "\n"))
     'face 'doom-dashboard-banner)))

(setq +dashboard-ascii-banner-fn #'viv-banner-ascii)

;; M-o jump between other windows.
(keymap-global-set "M-o" #'other-window)

;; in info buffers, don't evil mode
(after! info
  (evil-set-initial-state 'Info-mode 'emacs))

(setq which-key-sort-order #'which-key-local-then-key-order)

(setq ghostel-tramp-shell-integration t)

;; project commands

(defvar-local viv/project-commands nil
  "List of (LABEL . COMMAND) pairs for the current project.")
(put 'viv/project-commands 'safe-local-variable #'listp)

(defun viv/run-project-command ()
  "Pick a command from viv/project-commands and run it in the project root."
  (interactive)
  (unless viv/project-commands
    (user-error "No viv/project-commands defined in .dir-locals.el"))
    (let* ((choice (completing-read "Run project command: " viv/project-commands nil t))
           (cmd (cdr (assoc choice viv/project-commands)))
           (default-directory (projectile-ensure-project (projectile-project-root))))
      (compile cmd)))

(map! :leader
      :prefix "p"
      :desc "Run viv project command" "v" #'viv/run-project-command)


;; begin: custom buttons in some files
;;;  to iterate: M-x eval region all this, then M-x revert-buffer in target
;;;  to edit in buffer: run M-: and evaluate (set-text-properties (line-beginning-position) (line-end-position) nil)).
(defvar my/command-button-map
  (let ((map (make-sparse-keymap)))
    (set-keymap-parent map button-map)
    (define-key map (kbd "TAB") #'my/command-button-toggle)
    (define-key map (kbd "<tab>") #'my/command-button-toggle)
    map)
  "Keymap for command buttons, allowing TAB to toggle expansion.")

(defun my/command-button--execute (_btn)
  "Refresh line boundaries, re-parse the button at point, and run it."
  (my/command-button--parse-region (line-beginning-position) (line-end-position))
  (when-let ((btn (button-at (point))))
    (let ((text (buffer-substring-no-properties (button-start btn) (button-end btn))))
      (when (string-match "\\[BTN:\\([^|\n]+\\)|\\([^]\n]+?\\)\\(?:||\\([^]\n]+\\)\\)?\\]" text)
        (let* ((cmd (match-string 2 text))
               (dir (match-string 3 text))
               (default-directory (or dir default-directory)))
          (ghostel-shell-command cmd))))))

(defun my/command-button--parse-region (beg end)
  "Find and buttonize [BTN:...] tags between BEG and END."
  (with-silent-modifications
    (remove-text-properties beg end
                            '(button nil category nil face nil mouse-face nil
                              keymap nil action nil follow-link nil rear-nonsticky nil
                              display nil my-label nil))
    (save-excursion
      (goto-char beg)
      (while (re-search-forward "\\[BTN:\\([^|\n]+\\)|\\([^]\n]+?\\)\\(?:||\\([^]\n]+\\)\\)?\\]" end t)
        (let ((disp (concat "[" (match-string 1) "]")))
          (make-text-button (match-beginning 0) (match-end 0)
                            'display disp
                            'my-label disp
                            'keymap my/command-button-map
                            'action #'my/command-button--execute
                            'follow-link t
                            'rear-nonsticky t))))))

(defun my/command-button-toggle ()
  "Expand the button under point, or re-parse and collapse the line."
  (interactive)
  (let ((btn (button-at (point))))
    (if (and btn (get-text-property (button-start btn) 'display))
        ;; Currently collapsed -> expand to raw editable text
        (with-silent-modifications
          (remove-text-properties (button-start btn) (button-end btn) '(display nil)))
      ;; Currently expanded -> re-parse the whole line so edits & new boundaries apply
      (my/command-button--parse-region (line-beginning-position) (line-end-position)))))

(defun my/command-buttonize ()
  "Turn [BTN:Label|Command||Optional-TRAMP-Path] tags into interactive buttons."
  (interactive)
  (my/command-button--parse-region (point-min) (point-max))
  (add-hook 'after-save-hook #'my/command-buttonize nil t))


;; enable in yaml docs
(add-hook 'yaml-mode-hook #'my/command-buttonize)
(add-hook 'yaml-ts-mode-hook #'my/command-buttonize)

;; end: custom buttons in some files.
