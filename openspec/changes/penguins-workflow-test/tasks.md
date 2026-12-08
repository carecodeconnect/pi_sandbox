# Tasks

All commands run from `ds/` with `uv run`. CPU only. Framing answers for the skore
skills are in proposal.md (target, metric, validation, baseline).

## 1. Project setup

- [x] 1.1 `uv add polars plotnine great-tables` and `uv add --dev ruff ty pytest` (pin ty); verify `uv sync` succeeds and `uv run python -c "import polars, plotnine, great_tables"` exits 0
- [x] 1.2 Add a build system and `src/penguins_demo/` package to `pyproject.toml`; verify `uv run python -c "import penguins_demo"` exits 0 and `notebooks/starter.py` still opens
- [x] 1.3 Add ruff and ty settings and a `scripts/check` script (ruff check, ruff format --check, ty check, pytest); add `gallery/` to `.gitignore`; verify `scripts/check` exits 0 on the empty package
- [x] 1.4 Start `scripts/tmux-run ds scripts/ds-serve notebooks/penguins.py`; verify MLflow answers on 127.0.0.1:5000 and marimo on 127.0.0.1:2718, and `ss -ltn` shows neither on another address
- [x] 1.5 Run `uv run python -m skore_skills status`; verify it reports the workspace set up, with skore mode `mlflow` and tracking URI `http://127.0.0.1:5000` (set them if not)

## 2. Data

- [x] 2.1 Write `export_penguins()` saving `plotnine.data.penguins` to `data/penguins.parquet` with polars, and `load_penguins()` reading it; verify a test finds 344 rows, the expected columns and 11 incomplete rows

## 3. Frame and explore (skore skills)

- [x] 3.1 Run `frame-ml-problem` with the proposal's answers; verify `journal/JOURNAL.md` has a locked Modeling decisions table with target, metric, baseline and folds
- [x] 3.2 Run `explore-ml-data`; verify `data_analysis/data_analysis.md` and the skrub TableReport HTML exist and name the missing values and class balance

## 4. Plots and tables

- [x] 4.1 Set `theme_grey` once and write the species scatter plot (bill length vs bill depth) and the flipper length distribution plot; verify a test saves each as a non-empty PNG with the grey theme
- [x] 4.2 Write the Great Tables summary by species (count, mean measurements with units); verify a test renders HTML with all three species names and at most six columns

## 5. Build, test and evaluate the pipeline (skore skills)

- [x] 5.1 Baseline: run `model-ml-pipeline` then `build-ml-pipeline` for logistic regression; verify `experiments/01_*.py` defines the skrub DataOps graph and its journal note exists
- [x] 5.2 Run `smoke-test-ml-pipeline` for the baseline; verify its pytest passes under `scripts/check`
- [x] 5.3 Run `evaluate-ml-pipeline` for the baseline, with the dummy floor; verify a skore report with macro F1 and accuracy appears as a run in the MLflow `penguins` experiment
- [x] 5.4 Repeat 5.1 to 5.3 for histogram gradient boosting as `experiments/02_*.py`; verify a second report and MLflow run exist and re-running gives identical metrics
- [x] 5.5 Run `audit-ml-pipeline` on both reports; verify `audit/01_*.py` and `audit/02_*.py` exist and their findings are noted in the journal
- [x] 5.6 Write the plotnine model comparison plot and the Great Tables comparison table from the two reports' metrics; verify a test renders both

## 6. Render and Docker

- [x] 6.1 Write `python -m penguins_demo.render OUT_DIR` producing PNG plots, HTML tables and `index.html`; verify it fills an empty folder and a test checks every file is listed in the index
- [x] 6.2 Write `Dockerfile` and `.dockerignore` (uv image, `uv sync --frozen`, check → experiments against a temporary MLflow store → render); verify `docker build` succeeds
- [x] 6.3 Verify `docker run --rm --network none -v "$PWD/gallery/penguins:/out" <image>` exits 0 and fills the folder, and that a deliberately broken lint rule makes it exit non-zero with no `index.html` (revert after)

## 7. Notebook, phone check and docs

- [x] 7.1 Build `notebooks/penguins.py` through the marimo-pair skill, importing from `penguins_demo`: data summary, plots and summary table; verify every cell runs without error
- [x] 7.2 Phone check with the user, routes A (live notebook and MLflow UI), B (static gallery on 127.0.0.1) and C (images in the chat thread); verify the user confirms which routes show every plot and table readably
- [x] 7.3 Update `docs/18-voice-led-ml-workflow.md`: status line, the "not yet tested" phone line, the route results and any skore-skills friction found; verify the documented commands run as written
- [x] 7.4 Confirm both model runs are in MLflow and show the model comparison table and plot in the marimo notebook; verify the notebook's numbers match the `penguins` experiment in the MLflow UI

## Workflow follow-up

- Decide whether the demo stays in the repo as a worked example.
- Archive the change with `/openspec-archive-change` after review.
