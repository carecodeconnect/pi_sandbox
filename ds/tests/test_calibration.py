import numpy as np
import pandas as pd

from ds_checks.calibration import calibration_slope, expected_calibration_error, report


def _draw(n=20_000, seed=0):
    rng = np.random.default_rng(seed)
    p = rng.uniform(0.02, 0.98, n)
    return p, (rng.uniform(size=n) < p).astype(int)


def test_calibrated_forecasts_score_well():
    p, y = _draw()
    assert expected_calibration_error(y, p) < 0.02
    assert abs(calibration_slope(y, p) - 1) < 0.1


def test_overconfident_forecasts_have_slope_below_one():
    p, y = _draw()
    logit = np.log(p / (1 - p))
    extreme = 1 / (1 + np.exp(-2 * logit))
    assert calibration_slope(y, extreme) < 0.7


def test_report_flags_rare_labels():
    p, y = _draw(2_000)
    rare = np.zeros_like(y)
    rare[:5] = 1
    labels = pd.DataFrame({"common": y, "rare": rare})
    probs = pd.DataFrame({"common": p, "rare": np.full(len(y), 0.01)})
    out = report(labels, probs, min_events=100).set_index("label")
    assert bool(out.loc["common", "enough_data"])
    assert not bool(out.loc["rare", "enough_data"])
    assert out.loc["rare", "events"] == 5
