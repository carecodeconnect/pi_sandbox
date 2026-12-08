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
