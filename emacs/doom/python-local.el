;;; python-local.el --- Python LSP: Eglot + ty + Ruff, uv projects -*- lexical-binding: t; -*-

;; Loaded from config.el. Opening a Python file starts Eglot with one connection
;; that combines ty (types, navigation, completion) and Ruff (lint, fixes,
;; formatting, imports) through rass. Tools in a project's .venv/bin are used
;; first, then the global ones. Scripts with PEP 723 metadata get their own uv
;; environment.
;; Needs: uv tool install ty ruff rassumfrassum   (install/emacs-doom.sh does it)
;;   SPC c a   code action (Ruff fixes)      SPC c r   rename
;;   g d       definition                    K         documentation
;;   SPC m f   format buffer with Ruff

(setq eglot-python-preset-lsp-server 'rass
      eglot-python-preset-rass-tools '(ty ruff))

;; The package's autoloads set Eglot up and start it in Python buffers. The
;; explicit call covers the case where Eglot loaded first; it runs only once.
(after! eglot (eglot-python-preset-setup))

(map! :after python
      :map (python-mode-map python-ts-mode-map)
      :localleader
      :desc "Format buffer (Ruff)" "f" #'eglot-format-buffer)
