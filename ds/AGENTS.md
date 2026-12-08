# ds workspace: rules for agents

A data science workspace: marimo notebooks, scikit-learn + skrub + skore, MLflow.
Use `uv run` for everything; add packages with `uv add`.

## Harness: skore-skills (`.agents/skills/`)

Use the skills for the ML loop, in this order: `frame-ml-problem` →
`explore-ml-data` → `build-ml-pipeline` → `smoke-test-ml-pipeline` →
`evaluate-ml-pipeline` → `audit-ml-pipeline`. These rules override the skills:

- **Reports stay local.** When a skill asks where reports live, the answer is
  disk, or MLflow at `http://127.0.0.1:5000`. Never Skore Hub, and never any
  other remote server, unless the user says so in this session.
- **No commits or pushes by the harness.** Skip `persist-ml-git`. Commit only
  when the user asks.
- **Data stays on this machine.** Put datasets in `data/` (gitignored). No
  external APIs for data or models.
- **Notebooks are marimo.** Work in a running notebook through the
  `marimo-pair` skill, not by editing its `.py` file.
- **Log training runs to MLflow** as the `mlflow` skill describes.
- Ask before deleting reports, runs, experiments or data.
- **Acceptance scenarios come before code.** For anything a person will review, add a
  Given / When / Then scenario to `tests/acceptance/*.feature` in plain words, then
  the steps (pytest-bdd). `scripts/check` runs them and the status page shows them.
- **Results are shown as HTML, made by code.** Plots with plotnine, tables with Great
  Tables, pages with `python -m penguins_demo.render` (see the repo `AGENTS.md`,
  "Markdown or HTML"). Journals, design notes and plans stay Markdown.

## Known issues (found in the penguins workflow test, 2026-12-08)

- **skore from PyPI gives NaN metrics with skrub 0.12.** `pyproject.toml` pins skore to
  an upstream commit that fixes it (`[tool.uv.sources]`). Keep the pin until a skore
  release newer than 0.29.1 includes the fix. The cardcast project uses the same pin.
- **Setup comes first.** The skills stop until `python -m skore_skills status` shows
  `setup.pending` empty. It is recorded in `.skore`; do not run
  `skore_skills env init`, which writes a duplicate table into `pyproject.toml`.
- **Baseline.** When predicting labels, the framing step accepts only `dummy` or
  `production` as the baseline. Make the dummy experiment 01 and real models 02 onwards.
- **Folds.** Use shuffled `KFold` with a fixed seed when the table is sorted by the
  target. The skills forbid stratified folds.
- **Macro F1** is not a default skore metric: attach it with
  `.skb.with_scoring("f1_macro", name="macro_f1")`.
- **MLflow telemetry.** MLflow sends usage telemetry unless `MLFLOW_DISABLE_TELEMETRY=true`
  is set; `DO_NOT_TRACK=1` is ignored. `scripts/ds-serve` sets it for the server and
  the notebook. Scripts run on their own must set it too, or import `penguins_demo` first.
- **Dagster telemetry.** Run Dagster only through `scripts/dagster`, which sets
  `DAGSTER_HOME` to `dagster_home/`; its `dagster.yaml` turns telemetry off. Running
  `dagster` directly leaves telemetry on.
