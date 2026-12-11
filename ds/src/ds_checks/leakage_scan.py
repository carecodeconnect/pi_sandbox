"""Flag columns that predict the target suspiciously well on their own, and test rows
that also appear in the training data.

A feature that alone nearly determines the target is either the signal you hoped for or
a leak: recorded after the outcome, derived from the target, or a spurious correlate. The
scan cannot tell which; it lists candidates for a person to judge against the
"Known at predict" decision in the journal. Li et al. (2026) found that every agent they
tested kept such features.

    uv run python -m ds_checks.leakage_scan data/train.parquet --target species \\
        [--test data/test.parquet] [--threshold 0.95]
"""

from __future__ import annotations

import argparse
from dataclasses import dataclass
from pathlib import Path

import pandas as pd
from sklearn.model_selection import KFold, cross_val_score
from sklearn.tree import DecisionTreeClassifier, DecisionTreeRegressor


@dataclass
class Finding:
    column: str
    score: float
    reason: str


def _is_classification(y: pd.Series) -> bool:
    return not pd.api.types.is_float_dtype(y) or y.nunique() <= 20


def _encode(x: pd.Series) -> pd.DataFrame:
    if pd.api.types.is_numeric_dtype(x):
        return x.fillna(x.median()).to_frame()
    return x.astype("string").fillna("<missing>").astype("category").cat.codes.to_frame()


def single_feature_scores(df: pd.DataFrame, target: str, seed: int = 0) -> dict[str, float]:
    """Cross-validated score of a shallow tree on each column alone: balanced accuracy for
    classification, R² for regression."""
    y = df[target]
    classify = _is_classification(y)
    model = (
        DecisionTreeClassifier(max_depth=3, random_state=seed)
        if classify
        else DecisionTreeRegressor(max_depth=3, random_state=seed)
    )
    scoring = "balanced_accuracy" if classify else "r2"
    cv = KFold(n_splits=5, shuffle=True, random_state=seed)
    y_fit = y.astype("string").fillna("<missing>") if classify else y
    keep = y.notna()
    scores = {}
    for col in df.columns.drop(target):
        x = _encode(df.loc[keep, col])
        scores[col] = float(cross_val_score(model, x, y_fit[keep], cv=cv, scoring=scoring).mean())
    return scores


def scan(
    df: pd.DataFrame, target: str, test: pd.DataFrame | None = None, threshold: float = 0.95
) -> list[Finding]:
    findings = [
        Finding(col, score, "predicts the target almost alone: leaked, derived or spurious?")
        for col, score in single_feature_scores(df, target).items()
        if score >= threshold
    ]
    findings += [
        Finding(col, float("nan"), "name contains the target's name")
        for col in df.columns.drop(target)
        if target.lower() in col.lower() and col not in {f.column for f in findings}
    ]
    if test is not None:
        shared = [c for c in df.columns if c in test.columns and c != target]
        overlap = test[shared].merge(df[shared].drop_duplicates(), how="inner")
        if len(overlap):
            findings.append(
                Finding("<rows>", len(overlap) / len(test), "share of test rows also in train")
            )
    return findings


def report(findings: list[Finding]) -> str:
    if not findings:
        return "No suspect columns.\n"
    lines = ["| Column | Score | Why it is listed |", "|---|---|---|"]
    lines += [f"| `{f.column}` | {f.score:.3f} | {f.reason} |" for f in findings]
    return "\n".join(lines) + "\n"


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("train", type=Path)
    p.add_argument("--target", required=True)
    p.add_argument("--test", type=Path)
    p.add_argument("--threshold", type=float, default=0.95)
    a = p.parse_args()
    read = pd.read_parquet if a.train.suffix == ".parquet" else pd.read_csv
    test = read(a.test) if a.test else None
    print(report(scan(read(a.train), a.target, test, a.threshold)), end="")


if __name__ == "__main__":
    main()
