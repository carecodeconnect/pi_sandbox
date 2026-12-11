"""Per-label calibration report for probabilistic classifiers, binary or multi-label.

A forecast is only usable for a routing rule (accept above a threshold, send to a
person below it) if its probabilities mean what they say. This reports, for each
label, the numbers the clinical-prediction literature asks for at every validation
(Van Calster et al. 2019; Steyerberg 2019) rather than only a curve:

- calibration-in-the-large: mean observed minus mean predicted (ideal 0);
- calibration slope: the coefficient of a logistic fit of the outcome on the
  predicted log-odds (ideal 1; below 1 means forecasts are too extreme);
- expected calibration error over equal-width bins (Guo et al. 2017);
- Brier score;
- whether the label has enough events and non-events for a precise curve: few
  labels in a multi-label problem do, so a small label is flagged, not judged.

    uv run python -m ds_checks.calibration predictions.parquet \\
        --prob-prefix p_ --label-prefix y_ [--min-events 100]
"""

from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression

EPS = 1e-6


def expected_calibration_error(y: np.ndarray, p: np.ndarray, bins: int = 10) -> float:
    """Weighted mean gap between observed rate and mean forecast across equal-width bins."""
    edges = np.linspace(0, 1, bins + 1)
    idx = np.clip(np.digitize(p, edges[1:-1]), 0, bins - 1)
    gaps = [
        abs(y[idx == b].mean() - p[idx == b].mean()) * (idx == b).mean()
        for b in range(bins)
        if (idx == b).any()
    ]
    return float(sum(gaps))


def calibration_slope(y: np.ndarray, p: np.ndarray) -> float:
    """Logistic recalibration slope on the logit of the forecasts; nan when y has one class."""
    if y.min() == y.max():
        return float("nan")
    logit = np.log(np.clip(p, EPS, 1 - EPS) / (1 - np.clip(p, EPS, 1 - EPS)))
    fit = LogisticRegression(C=1e6).fit(logit.reshape(-1, 1), y)
    return float(fit.coef_[0, 0])


def report(labels: pd.DataFrame, probs: pd.DataFrame, min_events: int = 100) -> pd.DataFrame:
    """One row per label: events, in-the-large, slope, ECE, Brier and an enough-data flag."""
    rows = []
    for name in labels.columns:
        y = labels[name].to_numpy().astype(int)
        p = probs[name].to_numpy().astype(float)
        events = int(y.sum())
        rows.append(
            {
                "label": name,
                "n": len(y),
                "events": events,
                "in_the_large": float(y.mean() - p.mean()),
                "slope": calibration_slope(y, p),
                "ece": expected_calibration_error(y, p),
                "brier": float(np.mean((p - y) ** 2)),
                "enough_data": min(events, len(y) - events) >= min_events,
            }
        )
    return pd.DataFrame(rows)


def main() -> None:
    ap = argparse.ArgumentParser(description="Per-label calibration report.")
    ap.add_argument(
        "table", type=Path, help="parquet or csv: one probability and one 0/1 column per label"
    )
    ap.add_argument("--prob-prefix", default="p_")
    ap.add_argument("--label-prefix", default="y_")
    ap.add_argument("--min-events", type=int, default=100)
    a = ap.parse_args()
    df = pd.read_parquet(a.table) if a.table.suffix == ".parquet" else pd.read_csv(a.table)
    names = [c[len(a.label_prefix) :] for c in df.columns if c.startswith(a.label_prefix)]
    labels = df[[a.label_prefix + n for n in names]].set_axis(names, axis=1)
    probs = df[[a.prob_prefix + n for n in names]].set_axis(names, axis=1)
    print(report(labels, probs, a.min_events).to_string(index=False, float_format="%.3f"))


if __name__ == "__main__":
    main()
