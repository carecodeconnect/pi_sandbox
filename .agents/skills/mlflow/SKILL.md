---
name: mlflow
description: "Track ML experiments with the local MLflow server: log params, metrics and models from Python or a marimo notebook, then list and compare runs. Use when training or evaluating a model, tuning hyperparameters, or when the user mentions MLflow, runs or experiments."
---

A local MLflow tracking server runs at `http://127.0.0.1:5000` (start it with
`scripts/ds-serve`). Runs are stored in `ds/mlflow.db`, artifacts in
`ds/mlartifacts/`. Work from the `ds/` directory and use `uv run`. skore reports can
go to the same server: when the skore harness asks where reports live, MLflow
means this local server.

## Log a run

Every training run goes inside `mlflow.start_run()`. Log the parameters you
chose, the metrics you measured, and the model.

```python
import mlflow

mlflow.set_tracking_uri("http://127.0.0.1:5000")
mlflow.set_experiment("iris")

with mlflow.start_run(run_name="rf-100"):
    mlflow.log_params({"n_estimators": 100, "max_depth": 5})
    model.fit(X_train, y_train)
    mlflow.log_metric("accuracy", model.score(X_test, y_test))
    mlflow.sklearn.log_model(model, name="model")
```

For scikit-learn, `mlflow.sklearn.autolog()` before `fit` logs params,
training metrics and the model without the explicit calls.

In a marimo notebook, put the run in one cell and return the run ID as the
cell's last expression, so reruns are visible. Create the cell with the
`marimo-pair` skill, not by editing the `.py` file.

## Compare runs

```bash
cd ds && uv run python - <<'PY'
import mlflow
mlflow.set_tracking_uri("http://127.0.0.1:5000")
df = mlflow.search_runs(experiment_names=["iris"], order_by=["metrics.accuracy DESC"])
print(df[["run_id", "tags.mlflow.runName", "metrics.accuracy", "params.n_estimators"]].head(10))
PY
```

Report the best run's ID, its parameters and its metric. The user can open
the same runs at http://127.0.0.1:5000.

## Rules

- Check the server first: `curl -s http://127.0.0.1:5000/health` prints `OK`.
  If it doesn't, ask the user to run `scripts/ds-serve`.
- One experiment per question, one run per configuration. Name runs after
  what changed.
- Never delete runs or experiments unless the user asks.
- Log the metric on held-out data, and say which split it is.
