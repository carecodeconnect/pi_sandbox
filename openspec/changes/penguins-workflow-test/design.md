# Design

## Context

See proposal.md for motivation. Constraints from the repo:

- `ds/` is a uv project (Python ≥ 3.12) that is not installable today. It already has
  marimo 0.26, MLflow 3.18, scikit-learn 1.9, skore 0.29, skrub 0.12, pandas, altair.
- The skore skills are installed in `ds/.claude/skills/` and `ds/.agents/skills/`.
  They drive the loop through `python -m skore_skills status` and write to fixed
  places: `journal/JOURNAL.md`, `data_analysis/`, `experiments/NN_*.py`, `audit/`,
  `scratch/`. They build the pipeline as a skrub DataOps graph and evaluate only
  through `skore.evaluate`.
- `ds/AGENTS.md` overrides the skills: reports on disk or in local MLflow, never
  Skore Hub; skip `persist-ml-git`; data in `data/`; notebooks are marimo, edited
  through the marimo-pair skill; `uv run` and `uv add` for everything.
- `scripts/ds-serve [notebook.py]` starts MLflow (:5000) and marimo (:2718) on
  localhost. Neither is running now.
- The T3 Code server is on the Tailscale address only. docs/18 says T3 can stream
  local servers started from its terminal or its agents; this is untested.
- A benchmark is using the GPU and Docker. This change is CPU only.

## Goals / Non-Goals

**Goals:**
- The ML pipeline is built by the skore skills, not by hand-written model code.
- One plots-and-tables code path used by the notebook, the tests and the container.
- A static gallery that can be viewed without a live notebook.
- A recorded answer to "which viewing routes work on the phone".

**Non-Goals:**
- A reusable reporting framework. This is one demo.
- Running the notebook or MLflow server inside Docker.

## Decisions

1. **Data: `plotnine.data.penguins`, written once to `data/penguins.parquet` with
   polars.** The dataset ships inside plotnine, so there is no download, and the
   skills find it in `data/` where they expect it. Alternative: the `palmerpenguins`
   package (an extra dependency) or a CSV download (breaks the no-network rule).

2. **The skore skills own the model code.** Order: `frame-ml-problem` →
   `explore-ml-data` → `model-ml-pipeline` → `build-ml-pipeline` →
   `smoke-test-ml-pipeline` → `evaluate-ml-pipeline` → `audit-ml-pipeline`, once for
   the logistic baseline and once for gradient boosting. Framing answers are fixed
   in the proposal, so the skills' questions have ready answers. Skipped:
   `persist-ml-git` (per AGENTS.md), `research-ml-practice` and further
   `manage-ml-backlog` rounds (out of scope). Alternative: a hand-written
   `cross_validate` comparison, which would test none of the harness.

3. **Monitoring: three tools, one job each.** skrub `TableReport` for the data and
   the DataOps graph for the pipeline; skore reports and checks for evaluation;
   MLflow for run tracking and comparison. skore mode is `mlflow` with
   `tracking_uri=http://127.0.0.1:5000`, so every skore report is also an MLflow
   run. No new monitoring package is added; if `skore`'s MLflow mode needs an
   extra, add it with `uv add`.

4. **Plots-and-tables package, `ds/src/penguins_demo/`.** Functions that take a
   polars frame or skore report metrics and return plotnine plots and Great Tables
   tables. `ds/pyproject.toml` gets a build system so `uv sync` installs it in
   editable mode. The marimo notebook imports these and only displays. Alternative:
   all code in notebook cells, which ruff, ty, pytest and the container could not
   exercise.

5. **plotnine with `theme_set(theme_grey())` for every custom figure.** skore's own
   displays (confusion matrix, metrics summary) are matplotlib and are shown as
   they are; restyling them is not worth it for a workflow test. The model
   comparison plot is redrawn in plotnine from the report metrics.

6. **Missing values:** the 11 incomplete rows are kept in the summary table and
   left to the pipeline (imputation is a pipeline step, decided in
   `model-ml-pipeline`). The count is shown.

7. **Checks: ruff (lint + format) on package, tests, experiments and notebook; ty on
   package and tests only.** marimo cells and skrub DataOps produce type noise that
   says nothing about the analysis. One script, `ds/scripts/check`, runs ruff, ty
   and pytest (including the skills' smoke tests).

8. **Docker: one image, `ds/Dockerfile`,** from the official uv Python 3.12 image.
   Build copies `pyproject.toml` and `uv.lock` and runs `uv sync --frozen`. The
   default command runs `scripts/check`, then the experiment scripts against a
   temporary SQLite MLflow store (`MLFLOW_TRACKING_URI`), then a render module that
   writes PNG plots, HTML tables and `index.html` to `/out`. Run as
   `docker run --rm --network none -v ds/gallery/penguins:/out`. `gallery/` is
   gitignored and separate from the folders skore writes.

9. **Three phone routes, tested in order, results recorded in docs/18:**
   - A. Live marimo notebook on :2718 and MLflow UI on :5000, opened in T3 Code's
     browser tab.
   - B. The static gallery, served with `python -m http.server --bind 127.0.0.1`
     from a T3 terminal, opened the same way.
   - C. The agent attaches the PNG plots and table images in the chat thread.

   Route C does not depend on port streaming, so it is the fallback. The spec is
   met if any one route shows everything.

## Risks / Trade-offs

- [The skore skills are long and ask questions at each stage; the loop may stall or
  take several turns] → answers are fixed in the proposal; one model per session.
- [Experiment scripts hard-code the MLflow address, so the container cannot run
  them offline] → read the address from `MLFLOW_TRACKING_URI`; if the skills'
  template does not allow it, the container runs checks, smoke tests and render
  only, and that is recorded.
- [T3 on the phone cannot reach localhost servers on the P53] → routes A and B fail;
  route C still works. Record the failure; do not bind servers to the Tailscale
  address to work around it.
- [Great Tables are too wide for a phone screen] → six columns or fewer.
- [ty is pre-release and its rules change] → pin the version in the dev group.
- [Making `ds` installable changes `uv sync` for the existing notebook] → open the
  starter notebook once after the change.
- [Penguins is easy, both models score near 1.0] → acceptable; the test is of the
  workflow, not the model.
- [Docker build competes with the benchmark for CPU] → build once; layers cache.
- [Claude Code sends what it reads to Anthropic] → fine for this public dataset.

## Open Questions

- Whether to keep the demo in the repo afterwards as a worked example, or delete it
  once docs/18 is updated. Decide at archive time.
