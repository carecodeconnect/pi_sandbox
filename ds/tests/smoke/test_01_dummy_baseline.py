"""Smoke test for `experiments/01_dummy_baseline.py`."""

import polars as pl
import pytest

from penguins_demo import PROJECT_ROOT
from penguins_demo.data import TARGET_COL
from penguins_demo.pipeline import build_learner

DATA_DIR = PROJECT_ROOT / "data"
SPECIES = {"Adelie", "Chinstrap", "Gentoo"}


@pytest.fixture
def train_predict_envs(tmp_path):
    """Build a (train_env, predict_env, n_predict_grid_rows, y_true) tuple.

    Fit on a 240-row sample of the real table and predict the other 104 rows.
    The predict directory holds only the rows to score.
    """
    table = pl.read_parquet(DATA_DIR / "penguins.parquet").sample(
        fraction=1.0, shuffle=True, seed=0
    )
    train, predict = table.head(240), table.tail(table.height - 240)
    envs = []
    for name, part in (("train", train), ("predict", predict)):
        directory = tmp_path / name
        directory.mkdir()
        part.write_parquet(directory / "penguins.parquet")
        envs.append({"data_dir": str(directory)})
    return envs[0], envs[1], predict.height, predict[TARGET_COL].to_list()


def test_01_dummy_baseline(train_predict_envs):
    """Predict-time replay must produce one prediction per predict-grid row."""
    train_env, predict_env, n_predict_grid_rows, y_true = train_predict_envs

    learner = build_learner()
    learner.fit(train_env)
    predictions = learner.predict(predict_env)

    # HARD: structural correctness. One target, so one output.
    n_outputs = 1
    assert len(predictions) == n_predict_grid_rows, (
        f"got {len(predictions)} predictions for "
        f"{n_predict_grid_rows} predict-grid rows — the pipeline is dropping rows"
    )
    width = predictions.shape[1] if getattr(predictions, "ndim", 1) == 2 else 1
    assert width == n_outputs
    assert set(predictions) <= SPECIES

    # SOFT: values are not garbage.
    # The majority-class predictor has no cross-validated score to compare with:
    # it must predict a single species, and be right about as often as that
    # species occurs (44% of the table).
    assert len(set(predictions)) == 1
    accuracy = sum(p == t for p, t in zip(predictions, y_true, strict=True)) / len(y_true)
    assert 0.3 < accuracy < 0.6
