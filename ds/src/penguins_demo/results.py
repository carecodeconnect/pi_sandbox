"""Read the stored evaluation reports and return the scores to compare."""

import os

import polars as pl
import skore

EXPERIMENT = "penguins"
DEFAULT_TRACKING_URI = "http://127.0.0.1:5000"
MODELS = {
    "01_dummy_baseline": "Majority class",
    "02_logistic_regression": "Logistic regression",
    "03_gradient_boosting": "Gradient boosting",
}
METRICS = {"macro_f1": "macro_f1", "accuracy": "accuracy"}


def tracking_uri() -> str:
    """Where reports are stored: the local MLflow server unless the environment says otherwise."""
    return os.environ.get("MLFLOW_TRACKING_URI", DEFAULT_TRACKING_URI)


def collect_scores(uri: str | None = None) -> pl.DataFrame:
    """One row per model: mean and spread over folds of macro F1 and accuracy.

    Uses the most recent stored report for each experiment.
    """
    project = skore.Project(name=EXPERIMENT, mode="mlflow", tracking_uri=uri or tracking_uri())
    summary = project.summarize().frame().reset_index().sort_values("date")
    rows = []
    for stem, model in MODELS.items():
        stored = summary[summary["key"] == stem]
        if stored.empty:
            raise LookupError(f"no stored report for {stem}; run experiments/{stem}.py first")
        frame = project.get(stored["id"].iloc[-1]).metrics.summarize().frame()
        row: dict[str, str | float] = {"stem": stem, "model": model}
        for name, label in METRICS.items():
            mean, std = frame.loc[label].tolist()
            row[name] = float(mean)
            row[f"{name}_std"] = float(std)
        rows.append(row)
    return pl.DataFrame(rows)
