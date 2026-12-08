import polars as pl
import pytest


@pytest.fixture
def scores() -> pl.DataFrame:
    """Scores shaped like `results.collect_scores()` output, without needing a report store."""
    return pl.DataFrame(
        {
            "stem": ["01_dummy_baseline", "02_logistic_regression", "03_gradient_boosting"],
            "model": ["Majority class", "Logistic regression", "Gradient boosting"],
            "macro_f1": [0.204, 0.988, 0.980],
            "macro_f1_std": [0.011, 0.007, 0.014],
            "accuracy": [0.442, 0.988, 0.983],
            "accuracy_std": [0.035, 0.006, 0.012],
        }
    )
