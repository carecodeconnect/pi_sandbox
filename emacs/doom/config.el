;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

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
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
;; Default: Gruvbox Dark Soft.
;; Try others with SPC h t; to keep one, put its name here.
(setq doom-gruvbox-dark-variant "soft")
(setq doom-theme 'doom-gruvbox)

(setq doom-font (font-spec :family "Fira Code" :size 15))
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

;; Claude Code inside Emacs via agent-shell: SPC o c
(use-package! agent-shell
  :defer t
  :init
  (map! :leader :desc "Claude Code (agent-shell)" "o c" #'agent-shell)
  :config
  ;; Use the existing `claude` login (subscription), no API key.
  (setq agent-shell-anthropic-authentication
        (agent-shell-anthropic-make-authentication :login t))
  ;; Give the agent Emacs's environment (PATH for nvm/pyenv etc.).
  (setq agent-shell-anthropic-claude-environment
        (agent-shell-make-environment-variables :inherit-env t))
  ;; Open Claude below the file being edited (file on top).
  (setq agent-shell-display-action
        '((display-buffer-reuse-window display-buffer-in-direction)
          (direction . below)
          (window-height . 0.4)))
  ;; Go straight to Claude Code instead of asking which agent.
  (setq agent-shell-preferred-agent-config
        (agent-shell-anthropic-make-claude-code-config)))

;; Run the Emacs server so Claude's "emacs" skill can talk to this Emacs
;; through emacsclient.
(use-package! server
  :defer 1
  :config
  (unless (server-running-p) (server-start)))

;; Pick up changes made outside Emacs (e.g. by Claude) when there are no
;; unsaved edits.
(setq auto-revert-verbose nil
      auto-revert-interval 1)
(global-auto-revert-mode 1)

;; pi + local models via agent-shell: SPC o p / o P / o M
(load! "pi-local")

;; Python: Eglot with ty + Ruff (uv projects)
(load! "python-local")

;; Voice: dictate with whisper.el, SPC o v (build with install/whisper-el.sh)
(load! "voice-local")

;; Sidebar (SPC o e) and emoji images
(load! "ui-local")

;; Go, Rust, TypeScript and web: language servers and test keys
(load! "lang-local")

;; Data science files: code cells, CSV, Quarto
(load! "ds-local")
