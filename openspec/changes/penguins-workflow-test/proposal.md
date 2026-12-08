# Proposal

**Request as understood:** Run the voice-led ML workflow from docs/18 end to end on
the Palmer penguins dataset, using uv, polars, plotnine with `theme_grey`, Great
Tables, ruff, ty and Docker, and confirm that the plots and tables can be viewed in
T3 Code on the phone. It runs from Claude Code on the CPU, so the GPU stays free for
the benchmark.

## Why

Each part of the docs/18 workflow is installed and checked on its own, but the chain
has never been run end to end, and viewing results on the phone is marked "not yet
tested". A small, public, well-known dataset lets us test the whole chain without
private data and without the GPU.

## What Changes

- Add a penguins analysis to `ds/`: load the data with polars, draw plots with
  plotnine (`theme_grey`), build tables with Great Tables, and show them in a marimo
  notebook.
- Build the ML pipeline through the skore-skills loop, in the order `ds/AGENTS.md`
  gives: frame → explore → model → build → smoke test → evaluate → audit. Each
  step leaves a record (journal, data analysis, experiment script, skore report,
  audit), so the pipeline's construction can be followed and checked.
  - **Target:** `species` (Adelie, Chinstrap, Gentoo).
  - **Metric:** macro F1 (accuracy reported alongside).
  - **Validation:** 5-fold cross-validation, shuffled, fixed seed. (Changed during the build: the skore skills lock unstratified folds, and the table is sorted by species, so the folds are shuffled.)
  - **Baseline to beat:** logistic regression (experiment 02; the skills only accept a dummy as the named baseline, which is experiment 01). Candidate: histogram gradient
    boosting. A majority-class dummy is reported as the floor.
- Monitor with the packages already in `ds/`: skrub (data report, pipeline graph),
  skore (evaluation reports and checks) and MLflow (run tracking and comparison).
  skore reports are stored in the local MLflow server.
- Add ruff (lint and format) and ty (type check) to the `ds` project.
- Add a Docker image that runs the checks and renders every plot and table from a
  clean environment with no network access.
- Write the rendered plots and tables to a static report folder, so there is a way
  to view them that does not depend on a live notebook.
- Test three ways of viewing on the phone in T3 Code and record which work in
  docs/18.

**Out of scope:** local models and anything that needs the GPU; hyperparameter
tuning and backlog iterations beyond the two models; Skore Hub; changes to `scripts/ds-serve` or the T3
Code server setup; exposing marimo or MLflow on a network address; commits or pushes.

## Capabilities

### New Capabilities

- `ds-workflow-demo`: a reference analysis in `ds/` that exercises the whole
  workflow (data, plots, tables, model runs, quality checks, clean-environment
  render) and whose outputs can be viewed in T3 Code on a phone.

### Modified Capabilities

None. `openspec/specs/` is empty.

## Impact

- `ds/pyproject.toml`, `ds/uv.lock`: new dependencies (polars, plotnine,
  great-tables) and a dev group (ruff, ty, pytest). The project becomes installable
  so the notebook and tests can import the analysis code.
- New files under `ds/`: plots-and-tables package, tests, notebook, `Dockerfile`,
  `.dockerignore`, a gitignored `gallery/` folder, and the folders the skore
  skills write (`journal/`, `data_analysis/`, `experiments/`, `audit/`, `scratch/`).
- `ds/data/penguins.parquet`: a local copy of the dataset (gitignored).
- `docs/18-voice-led-ml-workflow.md`: status and phone-viewing results.
- MLflow: a new `penguins` experiment in the local server.
- Runs on CPU only. Docker builds share the CPU with the running benchmark.
