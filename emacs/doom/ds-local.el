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
