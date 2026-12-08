;;; ds-local.el --- data science files: cells, CSV, Quarto -*- lexical-binding: t; -*-

;; Loaded from config.el.

;; Python files split into cells with "# %%" lines: the skore experiment, audit and
;; data-analysis scripts in ds/, and jupytext notebooks. Move between cells and send
;; one to a Python REPL. marimo notebooks are plain Python too, but they are edited
;; through the running notebook (the marimo-pair skill), not cell by cell here.
;;   SPC m c n / c p   next / previous cell      SPC m c e   run the cell in the REPL
;;   SPC m c m         mark the cell
(use-package! code-cells
  :hook ((python-mode python-ts-mode) . my/code-cells-maybe)
  :config
  (map! :map code-cells-mode-map
        :localleader
        (:prefix ("c" . "cell")
         :desc "Next cell"     "n" #'code-cells-forward-cell
         :desc "Previous cell" "p" #'code-cells-backward-cell
         :desc "Run cell"      "e" #'code-cells-eval
         :desc "Mark cell"     "m" #'code-cells-mark-cell)))

(defun my/code-cells-maybe ()
  "Turn on `code-cells-mode' in Python files that contain cell markers."
  (when (save-excursion
          (goto-char (point-min))
          (re-search-forward "^# %%" (min (point-max) 20000) t))
    (code-cells-mode 1)))

;; CSV and TSV files as aligned columns; C-c C-a realigns after an edit.
(use-package! csv-mode
  :mode (("\\.csv\\'" . csv-mode) ("\\.tsv\\'" . tsv-mode))
  :hook (csv-mode . csv-align-mode))

;; Quarto documents (.qmd): Markdown with runnable code chunks.
(use-package! quarto-mode
  :mode (("\\.qmd\\'" . poly-quarto-mode)))

;; Design and acceptance, for review by people who do not read code.
;;
;; Mermaid diagrams (.mmd): C-c C-c draws the diagram in a buffer, C-c C-f draws a
;; file's diagram to an image beside it. Drawing goes through scripts/mmdc-chrome in
;; this repo, which makes the Mermaid renderer use the Chrome already installed.
(defvar my/mmdc-wrapper
  (let ((here (file-truename (or load-file-name buffer-file-name default-directory))))
    (expand-file-name "../../scripts/mmdc-chrome" (file-name-directory here)))
  "The repo's wrapper around the Mermaid command-line renderer.")

(use-package! mermaid-mode
  :mode (("\\.mmd\\'" . mermaid-mode) ("\\.mermaid\\'" . mermaid-mode))
  :config
  (setq mermaid-mmdc-location
        (if (file-executable-p my/mmdc-wrapper) my/mmdc-wrapper "mmdc")
        mermaid-output-format ".svg"))

;; Acceptance scenarios (.feature): Given / When / Then in plain words. The steps
;; behind them are Python (pytest-bdd), so the scenarios run with pytest.
;;   SPC m t a   run every scenario in this folder
(defun my/acceptance-run ()
  "Run the acceptance scenarios in this file's folder with pytest, through uv."
  (interactive)
  (let* ((folder (file-name-directory (buffer-file-name)))
         (default-directory (or (locate-dominating-file folder "pyproject.toml") folder)))
    (compile (format "uv run pytest %s -q" (shell-quote-argument (file-relative-name folder))))))

(use-package! feature-mode
  :mode ("\\.feature\\'" . feature-mode)
  :config
  (map! :map feature-mode-map
        :localleader
        (:prefix ("t" . "test")
         :desc "Run the scenarios" "a" #'my/acceptance-run)))
