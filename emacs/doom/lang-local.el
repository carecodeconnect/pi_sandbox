;;; lang-local.el --- Go, Rust, TypeScript and web: servers and tests -*- lexical-binding: t; -*-

;; Loaded from config.el. The Doom modules (go +lsp), (rust +lsp), (javascript +lsp),
;; web, json, yaml, docker, debugger and format do most of the work; Python is in
;; python-local.el. Tools come from install/emacs-langs.sh.
;;
;; Tests, under the localleader (SPC m) in each language:
;;   Go          SPC m t t  rerun last    t a  all in project   t s  test at point
;;               SPC m t f  this file     t n  nested test      t g  generate a test
;;   Rust        SPC m t a  all (cargo test)                    t t  test at point
;;   Python      SPC m t a  all (pytest)  t f  this file        t t  test at point
;;               SPC m t r  rerun last    t p  pytest options
;;   TypeScript  SPC m t a  all (jest)    t f  this file        t t  test at point
;; Debugger (dape): SPC d d starts a session; see M-x dape.

;; TypeScript 7 has its own language server, `tsc --lsp --stdio'. Versions 5 and 6
;; need typescript-language-server, which finds TypeScript only in the project's
;; node_modules unless it is told where a global one is. Use whichever matches the
;; TypeScript the project has, or the global one when it has none.
(defun my/typescript-lib (dir)
  "Return the lib directory of the TypeScript package under DIR, or nil."
  (let ((lib (expand-file-name "typescript/lib" dir)))
    (and (file-directory-p lib) lib)))

(defun my/typescript-server-contact (&rest _)
  "Language server command for the TypeScript this project uses."
  (let* ((root (locate-dominating-file default-directory "node_modules/typescript"))
         (local (and root (my/typescript-lib (expand-file-name "node_modules" root))))
         (lib (or local
                  (and (executable-find "npm")
                       (my/typescript-lib
                        (string-trim (shell-command-to-string "npm root -g 2>/dev/null"))))))
         (tsc (if local (expand-file-name "node_modules/.bin/tsc" root) "tsc")))
    (cond
     ((and lib (file-exists-p (expand-file-name "tsserver.js" lib)))
      `("typescript-language-server" "--stdio"
        :initializationOptions (:tsserver (:path ,lib))))
     (lib (list tsc "--lsp" "--stdio"))
     (t '("typescript-language-server" "--stdio")))))

(after! eglot
  (add-to-list 'eglot-server-programs
               '((js-mode js-ts-mode tsx-ts-mode typescript-ts-mode typescript-mode
                  typescript-tsx-mode)
                 . my/typescript-server-contact)))

;; Jest for TypeScript and JavaScript tests.
(use-package! jest-test-mode
  :hook ((typescript-mode typescript-ts-mode tsx-ts-mode typescript-tsx-mode
          js-mode js-ts-mode rjsx-mode)
         . jest-test-mode)
  :config
  (map! :map jest-test-mode-map
        :localleader
        (:prefix ("t" . "test")
         :desc "All tests"     "a" #'jest-test-run-all-tests
         :desc "This file"     "f" #'jest-test-run
         :desc "Test at point" "t" #'jest-test-run-at-point
         :desc "Rerun"         "r" #'jest-test-rerun-test)))

;; Python tests: pytest through uv, so the project's own environment is used. The
;; long-retired nose runner, which Doom puts on "t a" and "t r", is disabled in
;; packages.el; those keys run pytest.
(after! python-pytest
  (setq python-pytest-executable "uv run pytest")
  ;; Run from the nearest folder with a pyproject.toml, not the git root: a repo
  ;; can hold several Python projects, each with its own environment.
  (advice-add 'python-pytest--project-root :around
              (lambda (orig &rest args)
                (or (locate-dominating-file default-directory "pyproject.toml")
                    (apply orig args)))))
(map! :after python
      :map (python-mode-map python-ts-mode-map)
      :localleader
      (:prefix ("t" . "test")
       :desc "All tests"      "a" #'python-pytest
       :desc "Rerun last"     "r" #'python-pytest-repeat
       :desc "pytest options" "p" #'python-pytest-dispatch))
